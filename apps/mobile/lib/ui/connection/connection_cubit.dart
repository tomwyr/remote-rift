import 'dart:async';
import 'dart:ui';

import 'package:cancelable_stream/cancelable_stream.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_logging/remote_rift_logging.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';
import 'package:time/time.dart';

import '../../data/api_client.dart';
import '../../data/app_config.dart';
import '../../data/app_settings_store.dart';
import '../../data/diagnostic_events.dart';
import 'connection_state.dart';

class ConnectionCubit({
  required final AppConfig _appConfig,
  required final RemoteRiftApiClient _apiClient,
  required final ServiceRegistry _serviceRegistry,
  required final AppSettingsStore _settingsStore,
  required final AppLogger _logger,
}) extends Cubit<ConnectionState> {
  this : super(Initial());

  CancelableStream<RemoteRiftStatusResponse>? _statusStream;
  RetryScheduler? _reconnectScheduler;
  AppLifecycleListener? _lifecycleListener;
  Timer? _gameClientLaunchTimeout;

  void initialize() async {
    _assertInitializeState();
    _initLifecycleListener();
    await _initializeDiagnostics();
    if (isClosed) return;

    _connectToGameApi();
  }

  void reconnectAfterIncompatibility() {
    _assertRetryAfterIncompatibilityState();
    _connectToGameApi();
  }

  void reconnectAfterError() {
    final (connectionError, scheduler) = _assertRetryAfterErrorState();
    emit(connectionError.copyWith(reconnectTriggered: true));
    scheduler.trigger();
  }

  void launchGameClient() {
    final unavailableState = switch (state) {
      UnavailableGameClient state when state.launchStatus != .pending => state,
      _ => null,
    };
    if (unavailableState == null) return;

    emit(UnavailableGameClient(launchStatus: .pending));
    _gameClientLaunchTimeout = Timer(30.seconds, _resetGameClientLaunchStatus);
    _launchGameClient();
  }

  Future<void> _initializeDiagnostics() async {
    try {
      final settings = await _settingsStore.load();
      _logger.setEnabled(.file, settings.diagnosticLoggingEnabled);
    } on AppSettingsError {
      // Leave file capture off when the saved preference cannot be read.
    }

    _logger.appStarted();
  }

  void _resetGameClientLaunchStatus() {
    if (state case UnavailableGameClient(launchStatus: .pending)) {
      emit(UnavailableGameClient());
    }
  }

  void _connectToGameApi() async {
    emit(Connecting());
    await _verifyAndConnectGameApi();
    if (state case ConnectionError(cause: .serviceNotFound)) {
      _initReconnectScheduler();
    }
  }

  Future<void> _verifyAndConnectGameApi() async {
    switch (await _verifyApiConnection()) {
      case .allowed:
        _restartStatusStream();
      case .addressUnknown:
        emit(ConnectionError(cause: .serviceNotFound));
      case .apiVersionToLow:
        emit(ConnectedIncompatible(cause: .apiVersionTooLow));
    }
  }

  void _restartStatusStream() {
    final stream = _apiClient
        .getStatusStream(timeLimit: 10.seconds)
        .peek(
          onDone: () {
            _logger.statusInterrupted();
            _connectToGameApi();
          },
        )
        .cancelable();
    _statusStream?.cancel();
    _statusStream = stream;
    _listenStatus(stream);
  }

  void _listenStatus(Stream<RemoteRiftStatusResponse> statusStream) async {
    _connectApiCatching(() async {
      await for (var response in statusStream) {
        if (state case ConnectionError(:var cause)) {
          if (cause == .connectionLost || cause == .unknown) {
            _logger.statusRecovered();
          }
          _reconnectScheduler?.reset();
        }

        switch (response) {
          case RemoteRiftData(value: .ready):
            _gameClientLaunchTimeout?.cancel();
            if (state is! Connected) {
              _logger.statusChanged(response);
            }
            emit(Connected());

          case RemoteRiftData(value: .unavailable) || RemoteRiftError.unableToConnect:
            if (state is! UnavailableGameClient) {
              _logger.statusChanged(response);
              emit(UnavailableGameClient());
            }

          case RemoteRiftError error:
            final nextState = ConnectedWithError(cause: error);
            if (state != nextState) {
              _logger.statusChanged(response);
            }
            emit(nextState);
        }
      }
    });
  }

  Future<T?> _connectApiCatching<T>(FutureOr<T> Function() callback) async {
    try {
      return await callback();
    } catch (error) {
      _logger.statusInterrupted(error);
      if (state
          case Connecting() || Connected() || UnavailableGameClient() || ConnectedWithError()) {
        _initReconnectScheduler();
      }

      final ConnectionErrorCause cause = switch (error) {
        ApiConnectionTimeout() => .connectionLost,
        _ => .unknown,
      };
      emit(ConnectionError(cause: cause));
    }

    return null;
  }

  void _launchGameClient() async {
    try {
      await _apiClient.launchGameClient();
    } catch (error) {
      if (error is! RemoteRiftApiError) rethrow;
      if (state case UnavailableGameClient(launchStatus: .pending)) {
        _gameClientLaunchTimeout?.cancel();
        emit(UnavailableGameClient(launchStatus: .failed));
      }
    }
  }

  void _initReconnectScheduler() {
    _reconnectScheduler = RetryScheduler(backoff: .standard, onRetry: _verifyAndConnectGameApi)
      ..start();
  }

  @override
  Future<void> close() {
    _statusStream?.cancel();
    _reconnectScheduler?.reset();
    _lifecycleListener?.unregister();
    _gameClientLaunchTimeout?.cancel();
    return super.close();
  }
}

extension ConnectionLifecycleListener on ConnectionCubit {
  void _initLifecycleListener() {
    _lifecycleListener = AppLifecycleListener(listener: _onAppLifecycleChanged)..register();
  }

  void _onAppLifecycleChanged(AppLifecycleState from, AppLifecycleState to) {
    if (from == .paused) {
      switch (state) {
        case ConnectionError():
          _initReconnectScheduler();
        case Connecting() ||
            Connected() ||
            UnavailableGameClient() ||
            ConnectedWithError() ||
            ConnectedIncompatible():
          _connectToGameApi();
        case Initial():
          // No need to resume the connection at this point.
          break;
      }
    } else if (to == .paused) {
      _statusStream?.cancel();
      _reconnectScheduler?.reset();
    }
  }
}

extension ConnectionApiVerification on ConnectionCubit {
  Future<ConnectionApiVerificationResult> _verifyApiConnection() async {
    _logger.connectionStarted();
    try {
      final addresses = await _discoverAddresses();
      final serviceInfo = await _resolveApiAddress(addresses);
      if (serviceInfo == null) {
        _logger.connectionAddressUnresolved(found: addresses.isNotEmpty);
        return .addressUnknown;
      }
      if (!_verifyApiMinVersion(serviceInfo)) {
        _logger.connectionIncompatible();
        return .apiVersionToLow;
      }
    } catch (error) {
      _logger.connectionFailed(error);
      rethrow;
    }
    _logger.connectionCompleted();
    return .allowed;
  }

  Future<List<ServiceAddress>> _discoverAddresses() async {
    _logger.discoveryStarted();
    try {
      final addresses = await _serviceRegistry.discover(timeLimit: 5.seconds);
      _logger.discoveryCompleted(found: addresses.isNotEmpty);
      return addresses;
    } catch (error) {
      _logger.discoveryFailed(error);
      rethrow;
    }
  }

  Future<RemoteRiftApiServiceInfo?> _resolveApiAddress(
    List<ServiceAddress> addressCandidates,
  ) async {
    for (var next in addressCandidates) {
      _logger.serviceInfoStarted();
      try {
        _apiClient.setApiAddress(next.addressString);
        final serviceInfo = await _apiClient.getServiceInfo().timeout(2.seconds);
        _logger.serviceInfoCompleted();
        return serviceInfo;
      } catch (error) {
        _logger.serviceInfoCompleted(error);
        // Try the next endpoint resolved for the same service instance.
      }
    }

    _apiClient.setApiAddress(null);
    return null;
  }

  bool _verifyApiMinVersion(RemoteRiftApiServiceInfo info) {
    try {
      final apiVersion = Version.parse(info.version);
      final minVersion = Version.parse(_appConfig.apiMinVersion);
      return apiVersion.isAtLeast(minVersion);
    } on VersionError {
      // Give the benefit of the doubt and allow connection attempt
      return true;
    }
  }
}

enum ConnectionApiVerificationResult { addressUnknown, apiVersionToLow, allowed }

extension ConnectionCubitAssertions on ConnectionCubit {
  void _assertInitializeState() {
    if (state is! Initial) {
      throw StateError('Tried to initialize while not in initial state (was ${state.runtimeType})');
    }
  }

  void _assertRetryAfterIncompatibilityState() {
    if (state is! ConnectedIncompatible) {
      throw StateError(
        'Tried to reconnect while not in incompatibility state (was ${state.runtimeType})',
      );
    }
  }

  (ConnectionError, RetryScheduler) _assertRetryAfterErrorState() {
    final connectionError = switch (state) {
      ConnectionError state => state,
      _ => throw StateError(
        'Tried to reconnect while not in error state (was ${state.runtimeType})',
      ),
    };

    final scheduler = _reconnectScheduler;
    if (scheduler == null || scheduler.status == .idle) {
      throw StateError('Reconnect scheduler was not running while in connection error state');
    }

    return (connectionError, scheduler);
  }
}

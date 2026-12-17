import 'dart:async';

import 'package:bonsoir/bonsoir.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

class BonsoirServiceDiscovery implements ServiceDiscoveryBackend {
  @override
  ServiceDiscoverySession browse({required String type}) {
    return _BonsoirDiscoverySession(BonsoirDiscovery(type: type));
  }

  @override
  Future<ServiceBroadcast> publish({
    required String name,
    required String type,
    required int port,
  }) async {
    final broadcast = BonsoirBroadcast(
      service: BonsoirService(name: name, type: type, port: port),
    );

    try {
      await broadcast.initialize();
      await broadcast.start();
      return _BonsoirServiceBroadcast(broadcast);
    } catch (error) {
      await broadcast.ensureStopped();
      rethrow;
    }
  }
}

class _BonsoirDiscoverySession(final BonsoirDiscovery _discovery)
    implements ServiceDiscoverySession {
  @override
  Stream<ServiceDiscoveryEvent> get events {
    final eventStream = _discovery.eventStream ?? .empty();
    return eventStream.transform(
      .fromHandlers(
        handleData: (event, sink) {
          switch (event) {
            case BonsoirDiscoveryServiceFoundEvent():
              sink.add(ServiceAdvertised());
              event.service.resolve(_discovery.serviceResolver);

            case BonsoirDiscoveryServiceResolveFailedEvent():
              sink.add(ServiceResolutionFailed());

            case BonsoirDiscoveryServiceResolvedEvent():
              if (event.service case BonsoirService(:var hostAddresses, :var port)) {
                sink.add(ServiceResolved(hosts: hostAddresses, port: port));
              }

            default:
              break;
          }
        },
      ),
    );
  }

  @override
  Future<void> initialize() => _discovery.initialize();

  @override
  Future<void> start() => _discovery.start();

  @override
  Future<void> stop() => _discovery.ensureStopped();
}

class _BonsoirServiceBroadcast(final BonsoirBroadcast _broadcast) implements ServiceBroadcast {
  @override
  Future<void> dispose() => _broadcast.ensureStopped();
}

extension on BonsoirActionHandler {
  Future<void> ensureStopped() async {
    if (!isStopped) {
      await stop();
    }
  }
}

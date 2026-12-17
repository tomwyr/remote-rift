import 'dart:async';

import 'service_address.dart';
import 'service_discovery_backend.dart';

class ServiceRegistry({
  required final String _serviceName,
  required final String _serviceType,
  required final ServiceDiscoveryBackend _backend,
  final ServiceDiscoveryObserver? _observer,
}) {
  factory remoteRift({
    required ServiceDiscoveryBackend backend,
    ServiceDiscoveryObserver? observer,
  }) => ServiceRegistry(
    serviceName: 'Remote Rift',
    serviceType: '_remoterift._tcp',
    backend: backend,
    observer: observer,
  );

  Future<ServiceBroadcast> broadcast({required int port}) async {
    return await _backend.publish(name: _serviceName, type: _serviceType, port: port);
  }

  Future<List<ServiceAddress>> discover({Duration? timeLimit}) async {
    final session = _backend.browse(type: _serviceType);

    StreamIterator<ServiceDiscoveryEvent>? events;
    try {
      await session.initialize();

      // Attach the listener before starting discovery so the first event is captured.
      events = StreamIterator(session.events);
      var result = _resolveService(events);
      if (timeLimit != null) {
        result = result.timeout(timeLimit);
      }
      // Keep errors handled while start is pending. Awaiting result still propagates them.
      result.ignore();
      await session.start();
      return await result;
    } on TimeoutException {
      _observer?.onTimeout();
      return [];
    } finally {
      try {
        await events?.cancel();
      } finally {
        await session.stop();
      }
    }
  }

  Future<List<ServiceAddress>> _resolveService(
    StreamIterator<ServiceDiscoveryEvent> events,
  ) async {
    while (await events.moveNext()) {
      switch (events.current) {
        case ServiceAdvertised():
          _observer?.onServiceFound();

        case ServiceResolutionFailed():
          _observer?.onResolutionFailed();

        case ServiceResolved(:var hosts, :var port):
          final addresses = ServiceAddress.resolveAll(hosts: hosts, port: port);
          _observer?.onResolved(hosts, addresses);
          if (addresses.isNotEmpty) {
            return addresses;
          }
      }
    }

    return [];
  }
}

/// Receives callbacks for service discovery events.
class ServiceDiscoveryObserver({
  final void Function() onServiceFound = _ignoreEvent,
  final void Function() onResolutionFailed = _ignoreEvent,
  final void Function(List<String> reportedHosts, List<ServiceAddress> usableAddresses) onResolved =
      _ignoreResolution,
  final void Function() onTimeout = _ignoreEvent,
}) {
  static void _ignoreEvent() {}

  static void _ignoreResolution(List<String> _, List<ServiceAddress> _) {}
}

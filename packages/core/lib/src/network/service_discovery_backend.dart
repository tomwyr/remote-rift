abstract interface class ServiceDiscoveryBackend {
  ServiceDiscoverySession browse({required String type});

  Future<ServiceBroadcast> publish({
    required String name,
    required String type,
    required int port,
  });
}

abstract interface class ServiceDiscoverySession {
  Stream<ServiceDiscoveryEvent> get events;

  Future<void> initialize();

  Future<void> start();

  Future<void> stop();
}

abstract interface class ServiceBroadcast {
  Future<void> dispose();
}

sealed class ServiceDiscoveryEvent();

class ServiceAdvertised() extends ServiceDiscoveryEvent;

class ServiceResolutionFailed() extends ServiceDiscoveryEvent;

class ServiceResolved({
  required final List<String> hosts,
  required final int port,
}) extends ServiceDiscoveryEvent;

import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

class SwapsState({
  required final List<SwapRequest> requests,
  final Map<SwapKey, SwapStatus> statuses = const {},
}) extends Equatable {
  bool get hasSwaps => requests.isNotEmpty;

  SwapStatus statusOf(SwapRequest request) => statuses[request.swapKey] ?? .idle;

  bool canRespond(SwapRequest request) {
    return requests.contains(request) && statusOf(request).enabled;
  }

  SwapsState withRequests(List<SwapRequest> incoming) {
    return SwapsState(
      requests: incoming,
      statuses: {
        for (var request in incoming)
          if (statuses[request.swapKey] case var status? when requests.contains(request))
            request.swapKey: status,
      },
    );
  }

  SwapsState withStatus(SwapRequest request, SwapStatus status) {
    return SwapsState(
      requests: requests,
      statuses: {...statuses, request.swapKey: status},
    );
  }

  @override
  List<Object?> get props => [requests, statuses];
}

enum SwapStatus {
  idle,
  accepting,
  declining,
  completed,
  failed;

  bool get enabled => switch (this) {
    .idle || .failed => true,
    .accepting || .declining || .completed => false,
  };

  factory pending(SwapDecision decision) => switch (decision) {
    .accept => .accepting,
    .decline => .declining,
  };
}

enum SwapEvent { responseCompleted }

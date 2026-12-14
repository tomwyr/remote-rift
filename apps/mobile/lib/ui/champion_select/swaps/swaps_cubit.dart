import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/api_client.dart';
import 'swaps_state.dart';

class SwapsCubit({
  required final RemoteRiftApiClient _apiClient,
  required List<SwapRequest> requests,
}) extends Cubit<SwapsState> {
  this : super(SwapsState(requests: requests));

  final _pendingRevisions = <SwapKey, int>{};
  var _revision = 0;

  final _events = StreamController<SwapEvent>.broadcast();
  Stream<SwapEvent> get events => _events.stream;

  void updateRequests(List<SwapRequest> requests) {
    final next = state.withRequests(requests);
    _pendingRevisions.removeWhere((key, _) => !next.statuses.containsKey(key));
    emit(next);
  }

  void respond(SwapRequest request, SwapDecision decision) async {
    if (isClosed || !state.canRespond(request)) {
      return;
    }

    final key = request.swapKey;
    final revision = ++_revision;
    _pendingRevisions[key] = revision;
    emit(state.withStatus(request, .pending(decision)));

    final input = SwapResponseInput(type: request.type, id: request.id, decision: decision);
    try {
      await _apiClient.respondToSwap(input);
    } on RemoteRiftApiError {
      _finish(request, revision, .failed);
      return;
    }
    if (isClosed) return;

    _events.add(.responseCompleted);
    _finish(request, revision, .completed);
  }

  void _finish(SwapRequest request, int revision, SwapStatus status) {
    if (isClosed || _pendingRevisions[request.swapKey] != revision) {
      return;
    }
    _pendingRevisions.remove(request.swapKey);
    emit(state.withStatus(request, status));
  }

  @override
  Future<void> close() async {
    await [_events.close(), super.close()].wait;
  }
}

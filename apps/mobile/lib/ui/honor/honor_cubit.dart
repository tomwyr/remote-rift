import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:time/time.dart';

import '../../data/api_client.dart';
import '../common/action_status.dart';
import 'honor_state.dart';

class HonorCubit({
  required final RemoteRiftApiClient _apiClient,
  required PostGamePhase phase,
}) extends Cubit<HonorState> {
  this : super(.initial(phase));

  Timer? _continueTimer;
  Timer? _receivedHonorsTimer;

  final _events = StreamController<HonorEvent>.broadcast();
  Stream<HonorEvent> get events => _events.stream;

  void initialize() async {
    final ballotLoad = state.phase == .honor ? _loadBallot() : null;
    final receivedHonorsLoad = _loadReceivedHonors();
    await [?ballotLoad, receivedHonorsLoad].wait;
  }

  void updatePhase(PostGamePhase phase) async {
    if (phase == state.phase) return;

    emit(state.copyWith(phase: phase));
    switch (phase) {
      case .honor:
        await _loadBallot();
      case .statistics:
        _continueTimer?.cancel();
    }
  }

  void retryBallot() async {
    if (!state.canRetryBallot) return;

    final actions = state.actions.copyWith(vote: .idle);
    emit(state.copyWith(ballotStatus: .loading, actions: actions));
    await _loadBallot();
  }

  void honorTeammate(String recipientId) async {
    final (canVote, ballot) = (state.canVote, state.ballot);
    if (!canVote || ballot == null || !ballot.canHonor(recipientId)) {
      return;
    }

    final input = HonorTeammateInput(gameId: ballot.gameId, recipientId: recipientId);
    await _submitVote(input);
    if (isClosed || state.phase != .honor) {
      return;
    }
    await _refreshAfterVote(input);
  }

  void continueFromHonor() async {
    if (!state.canContinue) return;

    _continueTimer?.cancel();
    final actions = state.actions.copyWith(vote: .idle, continueFromHonor: .submitting);
    emit(state.copyWith(actions: actions));

    try {
      await _apiClient.continueFromHonor();
    } on RemoteRiftApiError {
      if (isClosed || state.phase != .honor) {
        return;
      }
      final failedActions = state.actions.copyWith(continueFromHonor: .failed);
      emit(state.copyWith(actions: failedActions));
    }
  }

  void playAgain() async {
    if (!state.canPlayAgain) return;

    final actions = state.actions.copyWith(playAgain: .submitting);
    emit(state.copyWith(actions: actions));

    var status = ActionStatus.idle;
    try {
      await _apiClient.playAgain();
    } on RemoteRiftApiError {
      status = .failed;
    }

    if (isClosed || state.phase != .statistics) {
      return;
    }
    final completedActions = state.actions.copyWith(playAgain: status);
    emit(state.copyWith(actions: completedActions));
  }

  Future<void> _loadBallot() async {
    final (status, ballot) = await _readBallot();
    if (isClosed || state.phase != .honor) {
      return;
    }
    emit(state.copyWith(ballot: ballot, ballotStatus: status));
  }

  Future<void> _submitVote(HonorTeammateInput input) async {
    final actions = state.actions.copyWith(
      vote: .submitting,
      pendingRecipientId: input.recipientId,
      continueFromHonor: .idle,
    );
    emit(state.copyWith(actions: actions));

    try {
      await _apiClient.honorTeammate(input);
    } on RemoteRiftApiError {
      // The write may have reached the client even if the response did not reach Mobile.
    }
  }

  Future<void> _refreshAfterVote(HonorTeammateInput input) async {
    final (status, refreshed) = await _readBallot();
    if (isClosed || state.phase != .honor) {
      return;
    }

    final confirmed = switch ((status, refreshed)) {
      (.loaded, var updated?) => updated.confirmsVote(input),
      _ => false,
    };

    final completedActions = state.actions.copyWith(
      vote: confirmed ? .idle : .failed,
      pendingRecipientId: null,
    );
    emit(state.copyWith(ballot: refreshed, ballotStatus: status, actions: completedActions));

    if (!confirmed) return;

    _events.add(.voteConfirmed);
    if (refreshed?.remainingVotes == 0) {
      _continueTimer = Timer(1.seconds, continueFromHonor);
    }
  }

  Future<(HonorLoadStatus, HonorBallot?)> _readBallot() async {
    var ballot = state.ballot;
    HonorLoadStatus status;
    try {
      ballot = await _apiClient.getHonorBallot();
      status = .loaded;
    } on RemoteRiftApiError {
      status = .failed;
    }
    return (status, ballot);
  }

  Future<void> _loadReceivedHonors() async {
    try {
      final honors = await _apiClient.getReceivedHonors();
      if (isClosed) return;
      final previous = state.receivedHonors;
      final gameId = state.ballot?.gameId ?? previous?.gameId;
      final firstStatisticsLoad = gameId == null && state.phase == .statistics;
      if (honors.gameId == gameId || firstStatisticsLoad) {
        emit(state.copyWith(receivedHonors: honors, receivedHonorsStatus: .loaded));
        if (_hasNewHonor(previous, honors)) {
          _events.add(.honorReceived);
        }
      }
    } on RemoteRiftApiError {
      if (isClosed) return;
      emit(state.copyWith(receivedHonorsStatus: .failed));
    } finally {
      if (!isClosed) {
        _receivedHonorsTimer = Timer(1.seconds, _loadReceivedHonors);
      }
    }
  }

  bool _hasNewHonor(ReceivedHonors? previous, ReceivedHonors current) {
    return previous != null &&
        previous.gameId == current.gameId &&
        current.teammateIds.any((id) => !previous.teammateIds.contains(id));
  }

  @override
  Future<void> close() async {
    _continueTimer?.cancel();
    _receivedHonorsTimer?.cancel();
    await [_events.close(), super.close()].wait;
  }
}

enum HonorEvent { voteConfirmed, honorReceived }

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:time/time.dart';

import '../../data/api_client.dart';
import 'honor_state.dart';

class HonorCubit({
  required final RemoteRiftApiClient _apiClient,
}) extends Cubit<HonorState> {
  this : super(.initial());

  Timer? _continueTimer;

  final _events = StreamController<HonorEvent>.broadcast();
  Stream<HonorEvent> get events => _events.stream;

  void initialize() async {
    await _loadBallot();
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
    if (isClosed) return;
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
      if (isClosed) return;
      final failedActions = state.actions.copyWith(continueFromHonor: .failed);
      emit(state.copyWith(actions: failedActions));
    }
  }

  Future<void> _loadBallot() async {
    final (status, ballot) = await _readBallot();
    if (isClosed) return;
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
    if (isClosed) return;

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

  Future<(HonorBallotStatus, HonorBallot?)> _readBallot() async {
    var ballot = state.ballot;
    HonorBallotStatus status;
    try {
      ballot = await _apiClient.getHonorBallot();
      status = .loaded;
    } on RemoteRiftApiError {
      status = .failed;
    }
    return (status, ballot);
  }

  @override
  Future<void> close() async {
    _continueTimer?.cancel();
    await [_events.close(), super.close()].wait;
  }
}

enum HonorEvent { voteConfirmed }

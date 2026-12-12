import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../common/action_status.dart';

part 'honor_state.g.dart';

@CopyWith()
class HonorState({
  required final PostGamePhase phase,
  required final HonorBallot? ballot,
  required final HonorLoadStatus ballotStatus,
  required final ReceivedHonors? receivedHonors,
  required final HonorLoadStatus receivedHonorsStatus,
  required final HonorActions actions,
}) extends Equatable {
  factory initial(PostGamePhase phase) => HonorState(
    phase: phase,
    ballot: null,
    ballotStatus: .loading,
    receivedHonors: null,
    receivedHonorsStatus: .loading,
    actions: HonorActions(),
  );

  bool get canContinue => phase == .honor && !actions.isWriting;

  bool get canPlayAgain => phase == .statistics && actions.playAgain != .submitting;

  bool get canRetryBallot => phase == .honor && ballotStatus == .failed && !actions.isWriting;

  bool get canVote {
    return phase == .honor &&
        ballotStatus == .loaded &&
        (ballot?.remainingVotes ?? 0) > 0 &&
        !actions.isWriting;
  }

  List<HonorPlayer> get teammates => switch (ballot) {
    HonorBallot(:var teammates) when teammates.isNotEmpty => [
      for (final teammate in teammates)
        HonorPlayer(id: teammate.recipientId, name: teammate.playerName),
    ],
    _ => receivedHonors?.teammates ?? const [],
  };

  bool isVotePending(String recipientId) {
    return actions.pendingRecipientId == recipientId;
  }

  @override
  List<Object?> get props => [
    phase,
    ballot,
    ballotStatus,
    receivedHonors,
    receivedHonorsStatus,
    actions,
  ];
}

@CopyWith()
class HonorActions({
  final ActionStatus vote = .idle,
  final String? pendingRecipientId,
  final ActionStatus continueFromHonor = .idle,
  final ActionStatus playAgain = .idle,
}) extends Equatable {
  bool get isWriting => vote == .submitting || continueFromHonor == .submitting;

  @override
  List<Object?> get props => [vote, pendingRecipientId, continueFromHonor, playAgain];
}

enum HonorLoadStatus { loading, loaded, failed }

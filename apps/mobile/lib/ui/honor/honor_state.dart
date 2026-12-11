import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../common/action_status.dart';

part 'honor_state.g.dart';

@CopyWith()
class HonorState({
  required final HonorBallot? ballot,
  required final HonorBallotStatus ballotStatus,
  required final HonorActions actions,
}) extends Equatable {
  factory initial() => HonorState(ballot: null, ballotStatus: .loading, actions: HonorActions());

  bool get canContinue => !actions.isWriting;

  bool get canRetryBallot => ballotStatus == .failed && !actions.isWriting;

  bool get canVote {
    return ballotStatus == .loaded && (ballot?.remainingVotes ?? 0) > 0 && !actions.isWriting;
  }

  @override
  List<Object?> get props => [ballot, ballotStatus, actions];
}

@CopyWith()
class HonorActions({
  final ActionStatus vote = .idle,
  final String? pendingRecipientId,
  final ActionStatus continueFromHonor = .idle,
}) extends Equatable {
  bool get isWriting => vote == .submitting || continueFromHonor == .submitting;

  @override
  List<Object?> get props => [vote, pendingRecipientId, continueFromHonor];
}

enum HonorBallotStatus { loading, loaded, failed }

import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'honor.g.dart';

@JsonSerializable()
class HonorBallot({
  required final int gameId,
  required final int remainingVotes,
  required final List<HonorTeammate> teammates,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$HonorBallotFromJson(json);

  Map<String, dynamic> toJson() => _$HonorBallotToJson(this);

  bool get hasUnusableVotes {
    return remainingVotes > 0 && teammates.every((teammate) => teammate.honored);
  }

  bool canHonor(String recipientId) {
    if (remainingVotes <= 0) return false;

    for (final teammate in teammates) {
      if (!teammate.honored && teammate.recipientId == recipientId) {
        return true;
      }
    }
    return false;
  }

  bool confirmsVote(HonorTeammateInput input) {
    if (gameId != input.gameId) {
      return false;
    }

    for (final teammate in teammates) {
      if (teammate.recipientId == input.recipientId && teammate.honored) {
        return true;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => [gameId, remainingVotes, teammates];
}

@JsonSerializable()
class HonorTeammate({
  required final String recipientId,
  required final String playerName,
  required final String championName,
  required final bool honored,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$HonorTeammateFromJson(json);

  Map<String, dynamic> toJson() => _$HonorTeammateToJson(this);

  @override
  List<Object?> get props => [recipientId, playerName, championName, honored];
}

@JsonSerializable()
class ReceivedHonors({
  required final int gameId,
  required final List<HonorPlayer> teammates,
  required final List<String> teammateIds,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$ReceivedHonorsFromJson(json);

  Map<String, dynamic> toJson() => _$ReceivedHonorsToJson(this);

  @override
  List<Object?> get props => [gameId, teammates, teammateIds];
}

@JsonSerializable()
class HonorPlayer({
  required final String id,
  required final String name,
}) extends Equatable {
  factory fromJson(Map<String, dynamic> json) => _$HonorPlayerFromJson(json);

  Map<String, dynamic> toJson() => _$HonorPlayerToJson(this);

  @override
  List<Object?> get props => [id, name];
}

@JsonSerializable()
class HonorTeammateInput({
  required final int gameId,
  required final String recipientId,
}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorTeammateInputFromJson(json);

  Map<String, dynamic> toJson() => _$HonorTeammateInputToJson(this);
}

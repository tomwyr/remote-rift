import 'dart:math';

import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import '../lcu/lcu_api_client_error.dart';
import '../models/honor.dart';

extension PostGameSequenceMapper on lcu.LolPreEndOfGameSequenceEvent {
  bool get isHonorVote => requireLcuField(name) == 'honor-vote';
}

extension HonorBallotMapper on lcu.LolHonorV2Ballot {
  HonorBallot toHonorBallot() {
    final votesCast = requireLcuField(honoredPlayers);
    final honoredRecipientIds = {
      for (final vote in votesCast) requireLcuField(vote.recipientPuuid),
    };
    final teammates = [
      for (final ally in requireLcuField(eligibleAllies))
        HonorTeammate(
          recipientId: requireLcuField(ally.puuid),
          playerName: requireLcuField(ally.summonerName),
          championName: requireLcuField(ally.championName),
          honored: honoredRecipientIds.contains(ally.puuid),
        ),
    ];
    final pool = requireLcuField(votePool);
    final votes = requireLcuField(pool.votes);
    return HonorBallot(
      gameId: requireLcuField(gameId),
      remainingVotes: max(0, votes - votesCast.length),
      teammates: teammates,
    );
  }
}

extension EndOfGameHonorMapper on lcu.LolEndOfGameEndOfGameStats {
  ReceivedHonors toReceivedHonors(List<lcu.LolHonorV2Honor> recognition) {
    final local = requireLcuField(localPlayer);
    final localId = requireLcuField(local.puuid);
    requireLcuField(local.summonerName);

    final teammates = <HonorPlayer>[];
    for (final team in requireLcuField(teams)) {
      final isPlayerTeam = requireLcuField(team.isPlayerTeam);
      for (final player in requireLcuField(team.players)) {
        final id = requireLcuField(player.puuid);
        final name = requireLcuField(player.summonerName);
        if (isPlayerTeam && id.isNotEmpty && id != localId) {
          teammates.add(HonorPlayer(id: id, name: name));
        }
      }
    }
    final senderIds = {for (final honor in recognition) requireLcuField(honor.senderPuuid)};
    final teammateIds = [
      for (final teammate in teammates)
        if (senderIds.contains(teammate.id)) teammate.id,
    ];
    return ReceivedHonors(
      gameId: requireLcuField(gameId),
      teammates: teammates,
      teammateIds: teammateIds,
    );
  }
}

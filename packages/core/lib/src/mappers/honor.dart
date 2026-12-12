import 'dart:math';

import '../lcu/lcu_models.dart' as lcu;
import '../models/honor.dart';

extension HonorBallotMapper on lcu.HonorBallot {
  HonorBallot toHonorBallot() {
    final honoredRecipientIds = {for (final vote in honoredPlayers) vote.recipientPuuid};
    final teammates = [
      for (final ally in eligibleAllies)
        HonorTeammate(
          recipientId: ally.puuid,
          playerName: ally.summonerName,
          championName: ally.championName,
          honored: honoredRecipientIds.contains(ally.puuid),
        ),
    ];
    return HonorBallot(
      gameId: gameId,
      remainingVotes: max(0, votePool.votes - honoredPlayers.length),
      teammates: teammates,
    );
  }
}

extension EndOfGameHonorMapper on lcu.EndOfGameStats {
  ReceivedHonors toReceivedHonors(List<lcu.HonorRecognition> recognition) {
    final teammates = [
      for (final team in teams)
        if (team.isPlayerTeam)
          for (final player in team.players)
            if (player.isOther(localPlayer))
              HonorPlayer(id: player.puuid, name: player.summonerName),
    ];
    final senderIds = {for (final honor in recognition) honor.senderPuuid};
    final teammateIds = [
      for (final teammate in teammates)
        if (senderIds.contains(teammate.id)) teammate.id,
    ];
    return ReceivedHonors(gameId: gameId, teammates: teammates, teammateIds: teammateIds);
  }
}

extension on lcu.EndOfGamePlayer {
  bool isOther(lcu.EndOfGamePlayer localPlayer) {
    return puuid.isNotEmpty && puuid != localPlayer.puuid;
  }
}

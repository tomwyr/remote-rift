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

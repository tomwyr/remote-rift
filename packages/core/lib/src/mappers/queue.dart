import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import '../models/queue.dart';

class GameQueueMapper {
  static GameQueue fromLcu(lcu.LolGameQueuesQueue queue) {
    return GameQueue(
      id: queue.id,
      name: queue.description,
      enabled: queue.isEnabled,
      category: _mapCategory(queue.gameSelectCategory),
      group: _mapModeGroup(queue.gameSelectModeGroup),
    );
  }

  static GameQueueCategory _mapCategory(String value) {
    return switch (value) {
      'kPvP' => .pvp,
      'kVersusAI' => .ai,
      _ => .other,
    };
  }

  static GameQueueGroup _mapModeGroup(String value) {
    return switch (value) {
      'kSummonersRift' => .summonersRift,
      'kARAM' => .aram,
      'kAlternativeLeagueGameModes' => .alternative,
      _ => .other,
    };
  }
}

class GameQueueFilter {
  static bool shouldDisplay(lcu.LolGameQueuesQueue queue) {
    if (!queue.isVisible || queue.isCustom) {
      return false;
    }
    if (queue.gameSelectModeGroup == 'kTeamFightTactics') {
      return false;
    }
    return true;
  }
}

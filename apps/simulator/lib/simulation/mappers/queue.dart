import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import '../simulator_queue.dart';

extension SimulatorQueueMapper on SimulatorQueue {
  lcu.LolGameQueuesQueue toLcuQueue() {
    return lcu.LolGameQueuesQueue(
      id: id,
      name: name,
      description: name,
      gameMode: gameMode,
      gameSelectCategory: 'kPvP',
      gameSelectModeGroup: modeGroup,
      isEnabled: true,
      isVisible: true,
      isCustom: false,
    );
  }

  lcu.LolGameflowQueue toLcuGameflowQueue() {
    return lcu.LolGameflowQueue(id: id, name: name, description: name, gameMode: gameMode);
  }
}

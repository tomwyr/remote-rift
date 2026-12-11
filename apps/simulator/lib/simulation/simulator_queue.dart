import 'package:remote_rift_core/lcu_protocol.dart';

import 'simulator_stage.dart';

enum SimulatorQueue({
  required final int id,
  required final String name,
  required final String gameMode,
  required final String modeGroup,
  required final int mapId,
  required final bool isDraft,
}) {
  draft(
    id: 400,
    name: 'Normal Draft Pick',
    gameMode: 'CLASSIC',
    modeGroup: GameSelectModeGroup.summonersRift,
    mapId: 11,
    isDraft: true,
  ),
  aram(
    id: 450,
    name: 'ARAM',
    gameMode: 'ARAM',
    modeGroup: GameSelectModeGroup.aram,
    mapId: 12,
    isDraft: false,
  );

  bool supportsStage(SimulatorStage stage) => switch (stage) {
    .planning || .localBan || .enemyBan || .teammatePick || .enemyPick => isDraft,
    _ => true,
  };
}

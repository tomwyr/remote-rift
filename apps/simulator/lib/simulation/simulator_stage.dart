import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:time/time.dart';

enum SimulatorStage(final lcu.LolGameflowGameflowPhase gameflowPhase) {
  home(.none),
  lobby(.lobby),
  searching(.matchmaking),
  readyCheck(.readyCheck),
  planning(.champSelect),
  localBan(.champSelect),
  enemyBan(.champSelect),
  teammatePick(.champSelect),
  enemyPick(.champSelect),
  localPick(.champSelect),
  finalization(.champSelect),
  gameStarting(.champSelect),
  inGame(.inProgress),
  waitingForStats(.waitingForStats),
  preEndOfGame(.preEndOfGame),
  endOfGame(.endOfGame);

  Duration? get duration => switch (this) {
    .home || .lobby || .preEndOfGame || .endOfGame => null,
    .searching => 6.seconds,
    .readyCheck => 10.seconds,
    .planning => 18.seconds,
    .localBan => 30.seconds,
    .enemyBan || .teammatePick || .enemyPick => 3.seconds,
    .localPick => 40.seconds,
    .finalization => 10.seconds,
    .gameStarting => 3.seconds,
    .inGame => 30.seconds,
    .waitingForStats => 2.seconds,
  };

  String? get championSelectPhase => switch (this) {
    .planning => 'PLANNING',
    .localBan || .enemyBan || .teammatePick || .enemyPick || .localPick => 'BAN_PICK',
    .finalization => 'FINALIZATION',
    .gameStarting => 'GAME_STARTING',
    _ => null,
  };
}

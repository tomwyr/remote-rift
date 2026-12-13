import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../common/action_status.dart';

part 'champion_select_state.g.dart';

@CopyWith()
class ChampionSelectState({
  required final ChampionSelect championSelect,
  required final ActionStatus lockInStatus,
}) extends Equatable {
  factory initial(ChampionSelect championSelect) => ChampionSelectState(
    championSelect: championSelect,
    lockInStatus: .idle,
  );

  bool get canLockIn => championSelect.actionAvailability.lockInChampion;

  bool get needsInput {
    final availability = championSelect.actionAvailability;
    return switch (championSelect.phase) {
      // Selecting a champion declares Pick Intent and completes the player's input.
      .planning => availability.pickChampion && championSelect.selectedChampionId == null,
      .banPick => availability.banChampion || availability.pickChampion,
      .finalization || .gameStarting => false,
    };
  }

  @override
  List<Object?> get props => [championSelect, lockInStatus];
}

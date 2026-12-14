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

  bool get needsInput {
    return switch (championSelect.phase) {
      // Selecting a champion declares Pick Intent and completes the player's input.
      .planning => allowsAction(.pickChampion) && championSelect.selectedChampionId == null,
      .banPick => allowsAction(.pickChampion) || allowsAction(.banChampion),
      .finalization || .gameStarting => false,
    };
  }

  bool allowsAction(ChampionSelectActionType action) =>
      championSelect.actionAvailability.allows(action);

  bool hasNewSwapsSince(ChampionSelectState previous) {
    final previousKeys = {for (var request in previous.championSelect.swaps) request.swapKey};
    for (var request in championSelect.swaps) {
      if (!previousKeys.contains(request.swapKey)) {
        return true;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => [championSelect, lockInStatus];
}

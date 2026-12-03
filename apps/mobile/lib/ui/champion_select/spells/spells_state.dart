import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/champion_select_catalog.dart';
import '../../common/action_status.dart';

part 'spells_state.g.dart';

sealed class SpellsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class Initial() extends SpellsState;

class Loading() extends SpellsState;

class Failed() extends SpellsState;

@CopyWith()
class Data({
  required final SummonerSpellCatalog catalog,
  required final SpellsActions actions,
}) extends SpellsState {
  @override
  List<Object?> get props => [catalog, actions];
}

@CopyWith()
class SpellsActions({
  required final ActionStatus firstSpell,
  required final ActionStatus secondSpell,
}) extends Equatable {
  factory initial() => SpellsActions(
    firstSpell: .idle,
    secondSpell: .idle,
  );

  ActionStatus statusOf(ChampionSelectSummonerSpellSlot slot) {
    return switch (slot) {
      .first => firstSpell,
      .second => secondSpell,
    };
  }

  @override
  List<Object?> get props => [firstSpell, secondSpell];
}

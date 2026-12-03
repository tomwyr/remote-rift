import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/champion_select_catalog.dart';
import '../../common/action_status.dart';

part 'champions_state.g.dart';

sealed class ChampionsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class Initial() extends ChampionsState;

class Loading() extends ChampionsState;

class Failed() extends ChampionsState;

@CopyWith()
class Data({
  required final ChampionCatalog catalog,
  required final ChampionsActions actions,
}) extends ChampionsState {
  @override
  List<Object?> get props => [catalog, actions];
}

@CopyWith()
class ChampionsActions({
  required final ActionStatus pickChampion,
  required final ActionStatus banChampion,
}) extends Equatable {
  factory initial() => ChampionsActions(
    pickChampion: .idle,
    banChampion: .idle,
  );

  ActionStatus statusOf(ChampionAction action) {
    return switch (action) {
      .pick => pickChampion,
      .ban => banChampion,
    };
  }

  @override
  List<Object?> get props => [pickChampion, banChampion];
}

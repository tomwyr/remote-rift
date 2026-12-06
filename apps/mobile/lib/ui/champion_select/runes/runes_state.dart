import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../common/action_status.dart';

part 'runes_state.g.dart';

@CopyWith()
class RunesState({
  required final RuneSessionSnapshot session,
  required final RuneCatalog catalog,
  required final ActionStatus selectRuneSetStatus,
}) extends Equatable {
  factory initial(RuneSessionSnapshot session) => RunesState(
    session: session,
    catalog: Initial(),
    selectRuneSetStatus: .idle,
  );

  bool get canSelect {
    return catalog is Data && selectRuneSetStatus != .submitting;
  }

  @override
  List<Object?> get props => [session, catalog, selectRuneSetStatus];

  bool needsCatalogReload(RunesState previous) {
    return previous.catalog is! Initial &&
        (session.championId != previous.session.championId ||
            session.position != previous.session.position);
  }
}

class RuneSessionSnapshot({
  required final int? championId,
  required final ChampionPosition? position,
  required final ActiveRuneSet? runeSet,
}) extends Equatable {
  factory from(ChampionSelect championSelect) => RuneSessionSnapshot(
    championId: championSelect.selectedChampionId,
    position: championSelect.position,
    runeSet: championSelect.runeSet,
  );

  @override
  List<Object?> get props => [championId, position, runeSet];
}

sealed class RuneCatalog extends Equatable {
  @override
  List<Object?> get props => [];
}

class Initial() extends RuneCatalog;

class Loading() extends RuneCatalog;

class Failed() extends RuneCatalog;

class Data({
  required final RuneSetCatalog catalog,
}) extends RuneCatalog {
  @override
  List<Object?> get props => [catalog];
}

enum RunesEvent { selectionCompleted }

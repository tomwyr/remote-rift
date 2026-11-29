import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../data/champion_history.dart';
import '../../data/champion_select_catalog_entry.dart';
import '../../data/models.dart';

part 'champion_select_state.g.dart';

sealed class const ChampionSelectState({
  required final ChampionSelect championSelect,
}) extends Equatable {
  bool get canLockIn => championSelect.actionAvailability.lockInChampion;

  ChampionSelectActionStatus statusOf(ChampionSelectAction action) => .idle;

  @override
  List<Object?> get props => [championSelect];
}

class const Initial({required super.championSelect}) extends ChampionSelectState;

class const Loading({required super.championSelect}) extends ChampionSelectState;

class const Failed({required super.championSelect}) extends ChampionSelectState;

@CopyWith()
class const Data({
  required super.championSelect,
  required final ChampionSelectCatalog catalog,
  required final ChampionHistory history,
  final Map<ChampionSelectAction, ChampionSelectActionStatus> actionStatuses = const {},
}) extends ChampionSelectState {
  @override
  List<Object?> get props => [...super.props, catalog, history, actionStatuses];

  @override
  ChampionSelectActionStatus statusOf(ChampionSelectAction action) {
    return actionStatuses[action] ?? .idle;
  }

  ChampionSelectCatalogGroups entries(
    ChampionSelectCatalogType type,
    ChampionSelectAction action, {
    required String query,
  }) {
    final recentIds = history.idsFor(action);
    final entries = _catalogEntries(type, query, recentIds);
    return entries.groupByPriority().withRecentHistoryOrder(recentIds);
  }

  List<ChampionSelectCatalogEntry> _catalogEntries(
    ChampionSelectCatalogType type,
    String query,
    List<int> recentIds,
  ) {
    final normalizedQuery = query.toLowerCase();
    return switch (type) {
      .champions => catalog.championEntries(
        query: normalizedQuery,
        unavailableIds: championSelect.unavailableChampionIds,
        recentIds: recentIds,
      ),
      .summonerSpells => catalog.summonerSpellEntries(query: normalizedQuery),
    };
  }
}

enum ChampionSelectCatalogType { champions, summonerSpells }

enum ChampionSelectEvent { actionCompleted, lockedIn }

enum ChampionSelectActionStatus { idle, submitting, failed }

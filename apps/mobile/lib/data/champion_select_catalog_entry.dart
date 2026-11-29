import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

class ChampionSelectCatalogEntry({
  required final int id,
  required final String name,
  required final bool isFavorite,
  required final bool isRecent,
  required final bool isEnabled,
}) {
  factory champion(
    ChampionSelectCatalogChampion champion, {
    required bool isRecent,
    required bool isEnabled,
  }) => ChampionSelectCatalogEntry(
    id: champion.id,
    name: champion.name,
    isFavorite: champion.isFavorite,
    isRecent: isRecent,
    isEnabled: isEnabled,
  );

  factory spell(ChampionSelectCatalogSummonerSpell spell) => ChampionSelectCatalogEntry(
    id: spell.id,
    name: spell.name,
    isFavorite: false,
    isRecent: false,
    isEnabled: true,
  );
}

extension ChampionSelectCatalogEntries on ChampionSelectCatalog {
  List<ChampionSelectCatalogEntry> championEntries({
    required String query,
    required List<int> unavailableIds,
    required List<int> recentIds,
  }) {
    final unavailableIdSet = {...unavailableIds};
    final recentIdSet = {...recentIds};
    final entriesById = {
      for (var champion in champions)
        if (champion.name.matches(query))
          champion.id: ChampionSelectCatalogEntry.champion(
            champion,
            isRecent: recentIdSet.contains(champion.id),
            isEnabled: !unavailableIdSet.contains(champion.id),
          ),
    };
    return entriesById.values.toList();
  }

  List<ChampionSelectCatalogEntry> summonerSpellEntries({required String query}) {
    return [
      for (var spell in summonerSpells)
        if (spell.name.matches(query)) .spell(spell),
    ];
  }
}

typedef ChampionSelectCatalogGroups = ({
  List<ChampionSelectCatalogEntry> recent,
  List<ChampionSelectCatalogEntry> favorites,
  List<ChampionSelectCatalogEntry> regular,
});

extension ChampionSelectCatalogGroupContents on ChampionSelectCatalogGroups {
  bool get isEmpty => recent.isEmpty && favorites.isEmpty && regular.isEmpty;

  ChampionSelectCatalogGroups withRecentHistoryOrder(List<int> recentIds) {
    if (recent.isEmpty) return this;
    final recentById = {for (var entry in recent) entry.id: entry};
    final orderedRecent = [
      for (var id in {...recentIds}) ?recentById[id],
    ];
    return (recent: orderedRecent, favorites: favorites, regular: regular);
  }
}

extension ChampionSelectCatalogEntryGrouping on List<ChampionSelectCatalogEntry> {
  ChampionSelectCatalogGroups groupByPriority() {
    final (favorites, remaining) = splitWhere((entry) => entry.isFavorite);
    final (recent, regular) = remaining.splitWhere((entry) => entry.isRecent && entry.isEnabled);
    return (recent: recent, favorites: favorites, regular: regular);
  }
}

extension on String {
  bool matches(String query) => toLowerCase().contains(query);
}

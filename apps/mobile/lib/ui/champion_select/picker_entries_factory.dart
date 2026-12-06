import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

import '../../data/champion_select_catalog.dart';
import '../../i18n/strings.g.dart';
import '../widgets/picker/picker_entry.dart';

abstract final class ChampionSelectPickerEntries {
  static List<PickerEntry<int?>> champions(
    ChampionCatalog catalog, {
    required ChampionAction action,
    required String query,
    required List<int> unavailableIds,
    required String? selectedName,
  }) {
    final normalizedQuery = query.toLowerCase();
    final unavailableIdSet = {...unavailableIds};

    final recentIds = catalog.history.idsFor(action);
    final recentIdSet = {...recentIds};

    final championsById = {
      for (var champion in catalog.champions)
        if (champion.name.toLowerCase().contains(normalizedQuery)) champion.id: champion,
    };
    final champions = championsById.values.toList();

    final (favorites, remaining) = champions.splitWhere((champion) => champion.isFavorite);
    final (recent, regular) = remaining.splitWhere((champion) => recentIdSet.contains(champion.id));

    final recentById = {for (var champion in recent) champion.id: champion};
    final orderedRecent = [
      for (var id in recentIdSet) ?recentById[id],
    ];

    final showNone = action == .ban && championsById.isNotEmpty;

    return [
      if (favorites.isNotEmpty) Section(title: t.championSelect.favorites),
      for (var champion in favorites) _championOption(champion, unavailableIdSet, selectedName),

      if (orderedRecent.isNotEmpty) Section(title: t.championSelect.recent),
      for (var champion in orderedRecent) _championOption(champion, unavailableIdSet, selectedName),

      if (showNone || regular.isNotEmpty) Section(title: t.championSelect.champions),
      if (showNone)
        Option(value: null, label: t.championSelect.none, showDivider: regular.isNotEmpty),
      for (var champion in regular) _championOption(champion, unavailableIdSet, selectedName),
    ];
  }

  static List<PickerEntry<int>> spells(
    SummonerSpellCatalog catalog, {
    required String query,
    required String? selectedName,
  }) {
    final normalizedQuery = query.toLowerCase();

    final spells = [
      for (var spell in catalog.spells)
        if (spell.name.toLowerCase().contains(normalizedQuery)) spell,
    ];

    return [
      if (spells.isNotEmpty) Section(title: t.championSelect.spellsLabel),
      for (var spell in spells)
        Option(value: spell.id, label: spell.name, selected: spell.name == selectedName),
    ];
  }

  static List<PickerEntry<RuneSetSelection>> runes(
    RuneSetCatalog catalog, {
    required ActiveRuneSet? runeSet,
  }) {
    return [
      if (catalog.recommended.isNotEmpty) Section(title: t.runes.recommended),
      for (var option in catalog.recommended) _runeOption(option, runeSet),

      if (catalog.saved.isNotEmpty) Section(title: t.runes.saved),
      for (var option in catalog.saved) _runeOption(option, runeSet),
    ];
  }

  static Option<int?> _championOption(
    ChampionSelectCatalogChampion champion,
    Set<int> unavailableIds,
    String? selectedName,
  ) {
    return Option(
      value: champion.id,
      label: champion.name,
      enabled: !unavailableIds.contains(champion.id),
      selected: champion.name == selectedName,
    );
  }

  static Option<RuneSetSelection> _runeOption(RuneSetOption option, ActiveRuneSet? runeSet) {
    return Option(
      value: option.selection,
      label: option.name,
      selected: runeSet?.matches(option.selection) ?? false,
    );
  }
}

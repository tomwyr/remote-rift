import '../../../data/champion_select_catalog_entry.dart';
import '../../../data/models.dart';

sealed class const ChampionSelectPickerEntry();

class const NoChampion({required final bool showDivider}) extends ChampionSelectPickerEntry;

class const Section({
  required final ChampionSelectPickerListSection section,
}) extends ChampionSelectPickerEntry;

class const Catalog({
  required final ChampionSelectCatalogEntry entry,
}) extends ChampionSelectPickerEntry;

enum ChampionSelectPickerListSection { favorites, recent, champions, spells }

extension ChampionSelectPickerListEntries on ChampionSelectCatalogGroups {
  List<ChampionSelectPickerEntry> toChampionPickerEntries({
    required ChampionSelectAction action,
  }) {
    final showNone = action.allowsNoChampion && !isEmpty;

    return [
      if (favorites.isNotEmpty) const Section(section: .favorites),
      for (var entry in favorites) Catalog(entry: entry),
      if (recent.isNotEmpty) const Section(section: .recent),
      for (var entry in recent) Catalog(entry: entry),
      if (showNone || regular.isNotEmpty) const Section(section: .champions),
      if (showNone) NoChampion(showDivider: regular.isNotEmpty),
      for (var entry in regular) Catalog(entry: entry),
    ];
  }

  List<ChampionSelectPickerEntry> toSpellPickerEntries() {
    return [
      if (regular.isNotEmpty) const Section(section: .spells),
      for (var entry in regular) Catalog(entry: entry),
    ];
  }
}

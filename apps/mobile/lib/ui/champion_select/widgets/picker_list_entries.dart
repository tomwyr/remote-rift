import '../../../data/champion_select_catalog_entry.dart';
import '../../../data/models.dart';

sealed class const ChampionSelectPickerEntry();

class const NoChampion() extends ChampionSelectPickerEntry;

class const Section({
  required final ChampionSelectPickerListSection section,
}) extends ChampionSelectPickerEntry;

class const Catalog({
  required final ChampionSelectCatalogEntry entry,
}) extends ChampionSelectPickerEntry;

enum ChampionSelectPickerListSection { favorites, recent, champions }

extension ChampionSelectPickerListEntries on ChampionSelectCatalogGroups {
  List<ChampionSelectPickerEntry> toPickerListEntries({
    required ChampionSelectAction action,
  }) {
    final showChampionsHeader =
        regular.isNotEmpty &&
        (action.allowsNoChampion || recent.isNotEmpty || favorites.isNotEmpty);

    return [
      if (action.allowsNoChampion) const NoChampion(),
      if (favorites.isNotEmpty) const Section(section: .favorites),
      for (var entry in favorites) Catalog(entry: entry),
      if (recent.isNotEmpty) const Section(section: .recent),
      for (var entry in recent) Catalog(entry: entry),
      if (showChampionsHeader) const Section(section: .champions),
      for (var entry in regular) Catalog(entry: entry),
    ];
  }
}

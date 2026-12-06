import '../lcu/lcu_runes.dart' as lcu;
import '../models/rune_set.dart';

extension PerkPageMapper on lcu.PerkPage {
  ActiveRuneSet toActiveRuneSet() {
    return ActiveRuneSet(
      name: name,
      pageId: id,
      recommendationId: runeRecommendationId,
      championId: recommendationChampionId,
    );
  }

  RuneSetOption? toSavedRuneSetOptionOrNull() {
    if (isTemporary || !isEditable) {
      return null;
    }

    return RuneSetOption(name: name, selection: SavedRuneSetSelection(id));
  }
}

extension PerkPagesMapper on List<lcu.PerkPage> {
  List<RuneSetOption> toSavedRuneSetOptions() {
    return [
      for (var page in this) ?page.toSavedRuneSetOptionOrNull(),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }
}

extension RecommendedPerkPagesMapper on List<lcu.RecommendedPerkPage> {
  List<RuneSetOption> toRecommendedRuneSetOptions({required int championId}) {
    return map((page) {
      final name = page.optionName;
      final perkIds = [for (var perk in page.perks) perk.id];
      final selection = RecommendedRuneSetSelection(
        recommendationId: page.recommendationId,
        championId: championId,
        keystoneName: page.keystone.name,
        primaryStyleId: page.primaryPerkStyleId,
        secondaryStyleId: page.secondaryPerkStyleId,
        perkIds: perkIds,
      );
      return RuneSetOption(name: name, selection: selection);
    }).toList();
  }
}

extension RecommendedPerkPageMapper on lcu.RecommendedPerkPage {
  String get optionName {
    final styleName = perks
        .where((perk) => perk.styleId == secondaryPerkStyleId)
        .map((perk) => perk.styleIdName)
        .nonNulls
        .firstOrNull;
    return styleName != null ? '${keystone.name} + $styleName' : keystone.name;
  }
}

extension RecommendedRuneSetSelectionMapper on RecommendedRuneSetSelection {
  lcu.TemporaryPerkPage toTemporaryPerkPage({required String championName}) {
    return lcu.TemporaryPerkPage(
      name: '$championName · $keystoneName',
      primaryStyleId: primaryStyleId,
      subStyleId: secondaryStyleId,
      selectedPerkIds: perkIds,
      runeRecommendationId: recommendationId,
      recommendationChampionId: championId,
    );
  }
}

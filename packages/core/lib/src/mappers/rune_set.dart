import 'package:remote_rift_utils/remote_rift_utils.dart';

import '../lcu/lcu_models.dart' as lcu;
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

    return RuneSetOption(
      name: name,
      selection: SavedRuneSetSelection(id),
      secondaryPathName: null,
    );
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
      final keystoneName = page.keystone.name;
      final secondaryPathName = page.secondaryPathName;
      final perkIds = [for (var perk in page.perks) perk.id];
      final selection = RecommendedRuneSetSelection(
        recommendationId: page.recommendationId,
        championId: championId,
        keystoneName: keystoneName,
        primaryStyleId: page.primaryPerkStyleId,
        secondaryStyleId: page.secondaryPerkStyleId,
        perkIds: perkIds,
      );
      return RuneSetOption(
        name: keystoneName,
        selection: selection,
        secondaryPathName: secondaryPathName,
      );
    }).toList();
  }
}

extension RecommendedPerkPageMapper on lcu.RecommendedPerkPage {
  String? get secondaryPathName {
    final styleName = perks
        .where((perk) => perk.styleId == secondaryPerkStyleId)
        .map((perk) => perk.styleIdName)
        .nonNulls
        .firstOrNull;
    if (styleName == null || styleName.isEmpty) return null;
    return styleName.capitalizeFirst();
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

extension RuneRecommendationPositionMapper on lcu.ChampPosition {
  lcu.RuneRecommendationPosition toRuneRecommendationPosition() {
    return switch (this) {
      .top => .top,
      .jungle => .jungle,
      .middle => .middle,
      .bottom => .bottom,
      .utility => .utility,
    };
  }
}

import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:remote_rift_utils/remote_rift_utils.dart';

import '../lcu/lcu_api_client_error.dart';
import '../models/rune_set.dart';
import 'champion_select.dart';
import 'lobby_role_preferences.dart';

extension PerkPageMapper on lcu.LolPerksPerkPageResource {
  ActiveRuneSet toActiveRuneSet() {
    requireLcuField(isTemporary);
    requireLcuField(isEditable);
    return ActiveRuneSet(
      name: requireLcuField(name),
      pageId: requireLcuField(id),
      recommendationId: runeRecommendationId,
      championId: recommendationChampionId,
    );
  }

  RuneSetOption? toSavedRuneSetOptionOrNull() {
    final pageId = requireLcuField(id);
    final pageName = requireLcuField(name);
    final temporary = requireLcuField(isTemporary);
    final editable = requireLcuField(isEditable);
    if (temporary || !editable) {
      return null;
    }

    return RuneSetOption(
      name: pageName,
      selection: SavedRuneSetSelection(pageId),
      secondaryPathName: null,
    );
  }
}

extension PerkPagesMapper on List<lcu.LolPerksPerkPageResource> {
  List<RuneSetOption> toSavedRuneSetOptions() {
    return [
      for (var page in this) ?page.toSavedRuneSetOptionOrNull(),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }
}

extension RecommendedPerkPagesMapper on List<lcu.LolPerksPerkUIRecommendedPage> {
  List<RuneSetOption> toRecommendedRuneSetOptions({required int championId}) {
    return map((page) {
      final keystone = requireLcuField(page.keystone);
      requireLcuField(keystone.id);
      final keystoneName = requireLcuField(keystone.name);
      final perks = requireLcuField(page.perks);
      for (final perk in perks) {
        requireLcuField(perk.name);
      }
      final secondaryPathName = page.secondaryPathName;
      final perkIds = [for (var perk in perks) requireLcuField(perk.id)];
      final selection = RecommendedRuneSetSelection(
        recommendationId: requireLcuField(page.recommendationId),
        championId: championId,
        keystoneName: keystoneName,
        primaryStyleId: requireLcuField(page.primaryPerkStyleId),
        secondaryStyleId: requireLcuField(page.secondaryPerkStyleId),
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

extension RecommendedPerkPageMapper on lcu.LolPerksPerkUIRecommendedPage {
  String? get secondaryPathName {
    final styleName = requireLcuField(perks)
        .where((perk) => perk.styleId == secondaryPerkStyleId)
        .map((perk) => perk.styleIdName)
        .nonNulls
        .firstOrNull;
    if (styleName == null || styleName.isEmpty) return null;
    return styleName.capitalizeFirst();
  }
}

extension RecommendedRuneSetSelectionMapper on RecommendedRuneSetSelection {
  lcu.LolPerksPerkPageResource toTemporaryPerkPage({required String championName}) {
    return lcu.LolPerksPerkPageResource(
      name: '$championName · $keystoneName',
      isTemporary: true,
      primaryStyleId: primaryStyleId,
      subStyleId: secondaryStyleId,
      selectedPerkIds: perkIds,
      runeRecommendationId: recommendationId,
      recommendationChampionId: championId,
    );
  }
}

extension RuneRecommendationPositionMapper on lcu.TeamBuilderDirectChampSelectSession {
  String resolveRuneRecommendationPosition(String? recommendedPosition) {
    final position = recommendedPosition ?? '';
    return switch (position) {
      'TOP' || 'JUNGLE' || 'MIDDLE' || 'BOTTOM' || 'UTILITY' => position,
      'NONE' || '' => localPlayer?.toChampionPosition()?.toLcuLobbyPositionPreference() ?? 'NONE',
      _ => throw LcuApiClientError.invalidResponse,
    };
  }
}

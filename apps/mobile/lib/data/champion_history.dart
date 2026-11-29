import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import 'models.dart';

part 'champion_history.g.dart';

@JsonSerializable()
class ChampionHistory({
  required List<int> pickIds,
  required List<int> banIds,
}) extends Equatable {
  static const limitPerAction = 5;

  final List<int> pickIds = _limitedIds(pickIds);
  final List<int> banIds = _limitedIds(banIds);

  factory empty() => ChampionHistory(pickIds: [], banIds: []);

  factory fromJson(Map<String, dynamic> json) => _$ChampionHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$ChampionHistoryToJson(this);

  List<int> idsFor(ChampionSelectAction action) {
    return switch (action) {
      .pickChampion => pickIds,
      .banChampion => banIds,
      .firstSpell || .secondSpell || .lockIn => const [],
    };
  }

  ChampionHistory recording(ChampionSelectChampionAction action, int championId) {
    return switch (action) {
      .pick => ChampionHistory(pickIds: [championId, ...pickIds], banIds: banIds),
      .ban => ChampionHistory(pickIds: pickIds, banIds: [championId, ...banIds]),
    };
  }

  static List<int> _limitedIds(List<int> ids) {
    return ids.toSet().take(limitPerAction).toList();
  }

  @override
  List<Object?> get props => [pickIds, banIds];
}

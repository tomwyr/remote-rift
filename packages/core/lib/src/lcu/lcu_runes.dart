import 'package:json_annotation/json_annotation.dart';

part 'lcu_runes.g.dart';

@JsonSerializable()
class PerkPage({
  required final int id,
  required final String name,
  required final bool isTemporary,
  required final bool isEditable,
  final String? runeRecommendationId,
  final int? recommendationChampionId,
}) {
  factory fromJson(Map<String, dynamic> json) => _$PerkPageFromJson(json);

  Map<String, dynamic> toJson() => _$PerkPageToJson(this);
}

@JsonSerializable()
class RecommendedPerkPage({
  required final String recommendationId,
  required final Perk keystone,
  required final List<Perk> perks,
  required final int primaryPerkStyleId,
  required final int secondaryPerkStyleId,
}) {
  factory fromJson(Map<String, dynamic> json) => _$RecommendedPerkPageFromJson(json);

  Map<String, dynamic> toJson() => _$RecommendedPerkPageToJson(this);
}

@JsonSerializable()
class TemporaryPerkPage({
  required final String name,
  required final int primaryStyleId,
  required final int subStyleId,
  required final List<int> selectedPerkIds,
  required final String runeRecommendationId,
  required final int recommendationChampionId,
}) {
  @JsonKey(includeToJson: true)
  final bool isTemporary = true;

  factory fromJson(Map<String, dynamic> json) => _$TemporaryPerkPageFromJson(json);

  Map<String, dynamic> toJson() => _$TemporaryPerkPageToJson(this);
}

@JsonSerializable()
class Perk({
  required final int id,
  required final String name,
  final int? styleId,
  final String? styleIdName,
}) {
  factory fromJson(Map<String, dynamic> json) => _$PerkFromJson(json);

  Map<String, dynamic> toJson() => _$PerkToJson(this);
}

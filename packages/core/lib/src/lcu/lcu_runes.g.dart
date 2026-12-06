// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lcu_runes.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PerkPage _$PerkPageFromJson(Map<String, dynamic> json) => PerkPage(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  isTemporary: json['isTemporary'] as bool,
  isEditable: json['isEditable'] as bool,
  runeRecommendationId: json['runeRecommendationId'] as String?,
  recommendationChampionId: (json['recommendationChampionId'] as num?)?.toInt(),
);

Map<String, dynamic> _$PerkPageToJson(PerkPage instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'isTemporary': instance.isTemporary,
  'isEditable': instance.isEditable,
  'runeRecommendationId': instance.runeRecommendationId,
  'recommendationChampionId': instance.recommendationChampionId,
};

RecommendedPerkPage _$RecommendedPerkPageFromJson(Map<String, dynamic> json) =>
    RecommendedPerkPage(
      recommendationId: json['recommendationId'] as String,
      keystone: Perk.fromJson(json['keystone'] as Map<String, dynamic>),
      perks: (json['perks'] as List<dynamic>)
          .map((e) => Perk.fromJson(e as Map<String, dynamic>))
          .toList(),
      primaryPerkStyleId: (json['primaryPerkStyleId'] as num).toInt(),
      secondaryPerkStyleId: (json['secondaryPerkStyleId'] as num).toInt(),
    );

Map<String, dynamic> _$RecommendedPerkPageToJson(
  RecommendedPerkPage instance,
) => <String, dynamic>{
  'recommendationId': instance.recommendationId,
  'keystone': instance.keystone.toJson(),
  'perks': instance.perks.map((e) => e.toJson()).toList(),
  'primaryPerkStyleId': instance.primaryPerkStyleId,
  'secondaryPerkStyleId': instance.secondaryPerkStyleId,
};

TemporaryPerkPage _$TemporaryPerkPageFromJson(Map<String, dynamic> json) =>
    TemporaryPerkPage(
      name: json['name'] as String,
      primaryStyleId: (json['primaryStyleId'] as num).toInt(),
      subStyleId: (json['subStyleId'] as num).toInt(),
      selectedPerkIds: (json['selectedPerkIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      runeRecommendationId: json['runeRecommendationId'] as String,
      recommendationChampionId: (json['recommendationChampionId'] as num)
          .toInt(),
    );

Map<String, dynamic> _$TemporaryPerkPageToJson(TemporaryPerkPage instance) =>
    <String, dynamic>{
      'name': instance.name,
      'primaryStyleId': instance.primaryStyleId,
      'subStyleId': instance.subStyleId,
      'selectedPerkIds': instance.selectedPerkIds,
      'runeRecommendationId': instance.runeRecommendationId,
      'recommendationChampionId': instance.recommendationChampionId,
      'isTemporary': instance.isTemporary,
    };

Perk _$PerkFromJson(Map<String, dynamic> json) => Perk(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  styleId: (json['styleId'] as num?)?.toInt(),
  styleIdName: json['styleIdName'] as String?,
);

Map<String, dynamic> _$PerkToJson(Perk instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'styleId': instance.styleId,
  'styleIdName': instance.styleIdName,
};

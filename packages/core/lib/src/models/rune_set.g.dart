// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rune_set.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ActiveRuneSet _$ActiveRuneSetFromJson(Map<String, dynamic> json) =>
    ActiveRuneSet(
      name: json['name'] as String?,
      pageId: (json['pageId'] as num).toInt(),
      recommendationId: json['recommendationId'] as String?,
      championId: (json['championId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ActiveRuneSetToJson(ActiveRuneSet instance) =>
    <String, dynamic>{
      'name': instance.name,
      'pageId': instance.pageId,
      'recommendationId': instance.recommendationId,
      'championId': instance.championId,
    };

RuneSetCatalog _$RuneSetCatalogFromJson(Map<String, dynamic> json) =>
    RuneSetCatalog(
      recommended: (json['recommended'] as List<dynamic>)
          .map((e) => RuneSetOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      saved: (json['saved'] as List<dynamic>)
          .map((e) => RuneSetOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RuneSetCatalogToJson(RuneSetCatalog instance) =>
    <String, dynamic>{
      'recommended': instance.recommended.map((e) => e.toJson()).toList(),
      'saved': instance.saved.map((e) => e.toJson()).toList(),
    };

RuneSetOption _$RuneSetOptionFromJson(Map<String, dynamic> json) =>
    RuneSetOption(
      name: json['name'] as String,
      selection: RuneSetSelection.fromJson(
        json['selection'] as Map<String, dynamic>,
      ),
      secondaryPathName: json['secondaryPathName'] as String?,
    );

Map<String, dynamic> _$RuneSetOptionToJson(RuneSetOption instance) =>
    <String, dynamic>{
      'name': instance.name,
      'selection': instance.selection.toJson(),
      'secondaryPathName': instance.secondaryPathName,
    };

SavedRuneSetSelection _$SavedRuneSetSelectionFromJson(
  Map<String, dynamic> json,
) => SavedRuneSetSelection((json['pageId'] as num).toInt());

Map<String, dynamic> _$SavedRuneSetSelectionToJson(
  SavedRuneSetSelection instance,
) => <String, dynamic>{
  'pageId': instance.pageId,
  'type': _$RuneSetSelectionTypeEnumMap[instance.type]!,
};

const _$RuneSetSelectionTypeEnumMap = {
  RuneSetSelectionType.saved: 'saved',
  RuneSetSelectionType.recommended: 'recommended',
};

RecommendedRuneSetSelection _$RecommendedRuneSetSelectionFromJson(
  Map<String, dynamic> json,
) => RecommendedRuneSetSelection(
  recommendationId: json['recommendationId'] as String,
  championId: (json['championId'] as num).toInt(),
  keystoneName: json['keystoneName'] as String,
  primaryStyleId: (json['primaryStyleId'] as num).toInt(),
  secondaryStyleId: (json['secondaryStyleId'] as num).toInt(),
  perkIds: (json['perkIds'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$RecommendedRuneSetSelectionToJson(
  RecommendedRuneSetSelection instance,
) => <String, dynamic>{
  'recommendationId': instance.recommendationId,
  'championId': instance.championId,
  'keystoneName': instance.keystoneName,
  'primaryStyleId': instance.primaryStyleId,
  'secondaryStyleId': instance.secondaryStyleId,
  'perkIds': instance.perkIds,
  'type': _$RuneSetSelectionTypeEnumMap[instance.type]!,
};

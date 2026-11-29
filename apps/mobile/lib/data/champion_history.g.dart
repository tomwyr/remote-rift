// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'champion_history.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChampionHistory _$ChampionHistoryFromJson(Map<String, dynamic> json) =>
    ChampionHistory(
      pickIds: (json['pickIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      banIds: (json['banIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$ChampionHistoryToJson(ChampionHistory instance) =>
    <String, dynamic>{'pickIds': instance.pickIds, 'banIds': instance.banIds};

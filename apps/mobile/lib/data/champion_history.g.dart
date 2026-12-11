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
      pickedAtById: (json['pickedAtById'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(int.parse(k), DateTime.parse(e as String)),
      ),
    );

Map<String, dynamic> _$ChampionHistoryToJson(ChampionHistory instance) =>
    <String, dynamic>{
      'pickedAtById': instance.pickedAtById.map(
        (k, e) => MapEntry(k.toString(), e.toIso8601String()),
      ),
      'pickIds': instance.pickIds,
      'banIds': instance.banIds,
    };

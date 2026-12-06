// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'role_preference_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RolePreferenceInput _$RolePreferenceInputFromJson(Map<String, dynamic> json) =>
    RolePreferenceInput(
      first: $enumDecode(_$ChampionPositionEnumMap, json['first']),
      second: $enumDecode(_$ChampionPositionEnumMap, json['second']),
    );

Map<String, dynamic> _$RolePreferenceInputToJson(
  RolePreferenceInput instance,
) => <String, dynamic>{
  'first': _$ChampionPositionEnumMap[instance.first]!,
  'second': _$ChampionPositionEnumMap[instance.second]!,
};

const _$ChampionPositionEnumMap = {
  ChampionPosition.top: 'top',
  ChampionPosition.jungle: 'jungle',
  ChampionPosition.middle: 'middle',
  ChampionPosition.bottom: 'bottom',
  ChampionPosition.support: 'support',
};

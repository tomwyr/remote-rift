// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swap.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PickOrderSwap _$PickOrderSwapFromJson(Map<String, dynamic> json) =>
    PickOrderSwap(
      id: (json['id'] as num).toInt(),
      sender: json['sender'] as String,
      current: (json['current'] as num).toInt(),
      proposed: (json['proposed'] as num).toInt(),
    );

Map<String, dynamic> _$PickOrderSwapToJson(PickOrderSwap instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sender': instance.sender,
      'current': instance.current,
      'proposed': instance.proposed,
      'type': _$SwapTypeEnumMap[instance.type]!,
    };

const _$SwapTypeEnumMap = {
  SwapType.pickOrder: 'pickOrder',
  SwapType.role: 'role',
};

RoleSwap _$RoleSwapFromJson(Map<String, dynamic> json) => RoleSwap(
  id: (json['id'] as num).toInt(),
  sender: json['sender'] as String,
  current: $enumDecode(_$ChampionPositionEnumMap, json['current']),
  proposed: $enumDecode(_$ChampionPositionEnumMap, json['proposed']),
);

Map<String, dynamic> _$RoleSwapToJson(RoleSwap instance) => <String, dynamic>{
  'id': instance.id,
  'sender': instance.sender,
  'current': _$ChampionPositionEnumMap[instance.current]!,
  'proposed': _$ChampionPositionEnumMap[instance.proposed]!,
  'type': _$SwapTypeEnumMap[instance.type]!,
};

const _$ChampionPositionEnumMap = {
  ChampionPosition.top: 'top',
  ChampionPosition.jungle: 'jungle',
  ChampionPosition.middle: 'middle',
  ChampionPosition.bottom: 'bottom',
  ChampionPosition.support: 'support',
};

SwapResponseInput _$SwapResponseInputFromJson(Map<String, dynamic> json) =>
    SwapResponseInput(
      type: $enumDecode(_$SwapTypeEnumMap, json['type']),
      id: (json['id'] as num).toInt(),
      decision: $enumDecode(_$SwapDecisionEnumMap, json['decision']),
    );

Map<String, dynamic> _$SwapResponseInputToJson(SwapResponseInput instance) =>
    <String, dynamic>{
      'type': _$SwapTypeEnumMap[instance.type]!,
      'id': instance.id,
      'decision': _$SwapDecisionEnumMap[instance.decision]!,
    };

const _$SwapDecisionEnumMap = {
  SwapDecision.accept: 'accept',
  SwapDecision.decline: 'decline',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PreGame _$PreGameFromJson(Map<String, dynamic> json) => PreGame(
  availableQueues: (json['availableQueues'] as List<dynamic>)
      .map((e) => GameQueue.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PreGameToJson(PreGame instance) => <String, dynamic>{
  'availableQueues': instance.availableQueues.map((e) => e.toJson()).toList(),
};

Lobby _$LobbyFromJson(Map<String, dynamic> json) => Lobby(
  state: $enumDecode(_$GameLobbyStateEnumMap, json['state']),
  rolePreferences: json['rolePreferences'] == null
      ? null
      : LobbyRolePreferences.fromJson(
          json['rolePreferences'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$LobbyToJson(Lobby instance) => <String, dynamic>{
  'state': _$GameLobbyStateEnumMap[instance.state]!,
  'rolePreferences': instance.rolePreferences?.toJson(),
};

const _$GameLobbyStateEnumMap = {
  GameLobbyState.idle: 'idle',
  GameLobbyState.searching: 'searching',
};

UnselectedLobbyRolePreferences _$UnselectedLobbyRolePreferencesFromJson(
  Map<String, dynamic> json,
) => UnselectedLobbyRolePreferences();

Map<String, dynamic> _$UnselectedLobbyRolePreferencesToJson(
  UnselectedLobbyRolePreferences instance,
) => <String, dynamic>{
  'state': _$LobbyRolePreferencesStateEnumMap[instance.state]!,
};

const _$LobbyRolePreferencesStateEnumMap = {
  LobbyRolePreferencesState.unselected: 'unselected',
  LobbyRolePreferencesState.fill: 'fill',
  LobbyRolePreferencesState.selection: 'selection',
};

FillLobbyRolePreferences _$FillLobbyRolePreferencesFromJson(
  Map<String, dynamic> json,
) => FillLobbyRolePreferences();

Map<String, dynamic> _$FillLobbyRolePreferencesToJson(
  FillLobbyRolePreferences instance,
) => <String, dynamic>{
  'state': _$LobbyRolePreferencesStateEnumMap[instance.state]!,
};

LobbyRoleSelection _$LobbyRoleSelectionFromJson(Map<String, dynamic> json) =>
    LobbyRoleSelection(
      first: $enumDecode(_$ChampionPositionEnumMap, json['first']),
      second: $enumDecode(_$ChampionPositionEnumMap, json['second']),
    );

Map<String, dynamic> _$LobbyRoleSelectionToJson(LobbyRoleSelection instance) =>
    <String, dynamic>{
      'first': _$ChampionPositionEnumMap[instance.first]!,
      'second': _$ChampionPositionEnumMap[instance.second]!,
      'state': _$LobbyRolePreferencesStateEnumMap[instance.state]!,
    };

const _$ChampionPositionEnumMap = {
  ChampionPosition.top: 'top',
  ChampionPosition.jungle: 'jungle',
  ChampionPosition.middle: 'middle',
  ChampionPosition.bottom: 'bottom',
  ChampionPosition.support: 'support',
};

Found _$FoundFromJson(Map<String, dynamic> json) => Found(
  state: $enumDecode(_$GameFoundStateEnumMap, json['state']),
  answerMaxTime: const DurationSecondsConverter().fromJson(
    (json['answerMaxTime'] as num).toDouble(),
  ),
  answerTimeLeft: const DurationSecondsConverter().fromJson(
    (json['answerTimeLeft'] as num).toDouble(),
  ),
);

Map<String, dynamic> _$FoundToJson(Found instance) => <String, dynamic>{
  'state': _$GameFoundStateEnumMap[instance.state]!,
  'answerMaxTime': const DurationSecondsConverter().toJson(
    instance.answerMaxTime,
  ),
  'answerTimeLeft': const DurationSecondsConverter().toJson(
    instance.answerTimeLeft,
  ),
};

const _$GameFoundStateEnumMap = {
  GameFoundState.pending: 'pending',
  GameFoundState.accepted: 'accepted',
  GameFoundState.declined: 'declined',
};

ChampionSelect _$ChampionSelectFromJson(Map<String, dynamic> json) =>
    ChampionSelect(
      phase: $enumDecode(_$ChampionSelectPhaseEnumMap, json['phase']),
      turn: $enumDecodeNullable(_$ChampionSelectTurnEnumMap, json['turn']),
      timeLeft: const DurationMillisecondsConverter().fromJson(
        (json['timeLeft'] as num).toInt(),
      ),
      champion: json['champion'] == null
          ? null
          : Champion.fromJson(json['champion'] as Map<String, dynamic>),
      championAction: $enumDecodeNullable(
        _$ChampionActionEnumMap,
        json['championAction'],
      ),
      unavailableChampionIds: (json['unavailableChampionIds'] as List<dynamic>)
          .map((e) => (e as num).toInt())
          .toList(),
      position: $enumDecodeNullable(
        _$ChampionPositionEnumMap,
        json['position'],
      ),
      spell1: json['spell1'] == null
          ? null
          : SummonerSpell.fromJson(json['spell1'] as Map<String, dynamic>),
      spell2: json['spell2'] == null
          ? null
          : SummonerSpell.fromJson(json['spell2'] as Map<String, dynamic>),
      actionAvailability: ChampionSelectActionAvailability.fromJson(
        json['actionAvailability'] as Map<String, dynamic>,
      ),
      selectedChampionId: (json['selectedChampionId'] as num?)?.toInt(),
      swaps: (json['swaps'] as List<dynamic>)
          .map((e) => SwapRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
      runeSet: json['runeSet'] == null
          ? null
          : ActiveRuneSet.fromJson(json['runeSet'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChampionSelectToJson(
  ChampionSelect instance,
) => <String, dynamic>{
  'phase': _$ChampionSelectPhaseEnumMap[instance.phase]!,
  'turn': _$ChampionSelectTurnEnumMap[instance.turn],
  'timeLeft': const DurationMillisecondsConverter().toJson(instance.timeLeft),
  'champion': instance.champion?.toJson(),
  'championAction': _$ChampionActionEnumMap[instance.championAction],
  'unavailableChampionIds': instance.unavailableChampionIds,
  'position': _$ChampionPositionEnumMap[instance.position],
  'spell1': instance.spell1?.toJson(),
  'spell2': instance.spell2?.toJson(),
  'actionAvailability': instance.actionAvailability.toJson(),
  'selectedChampionId': instance.selectedChampionId,
  'swaps': instance.swaps.map((e) => e.toJson()).toList(),
  'runeSet': instance.runeSet?.toJson(),
};

const _$ChampionSelectPhaseEnumMap = {
  ChampionSelectPhase.planning: 'planning',
  ChampionSelectPhase.banPick: 'banPick',
  ChampionSelectPhase.finalization: 'finalization',
  ChampionSelectPhase.gameStarting: 'gameStarting',
};

const _$ChampionSelectTurnEnumMap = {
  ChampionSelectTurn.playerBan: 'playerBan',
  ChampionSelectTurn.playerPick: 'playerPick',
  ChampionSelectTurn.teammateBan: 'teammateBan',
  ChampionSelectTurn.teammatePick: 'teammatePick',
  ChampionSelectTurn.enemyBan: 'enemyBan',
  ChampionSelectTurn.bothTeamsBan: 'bothTeamsBan',
  ChampionSelectTurn.enemyPick: 'enemyPick',
};

const _$ChampionActionEnumMap = {
  ChampionAction.pick: 'pick',
  ChampionAction.ban: 'ban',
};

SummonerSpell _$SummonerSpellFromJson(Map<String, dynamic> json) =>
    SummonerSpell(name: json['name'] as String);

Map<String, dynamic> _$SummonerSpellToJson(SummonerSpell instance) =>
    <String, dynamic>{'name': instance.name};

PostGame _$PostGameFromJson(Map<String, dynamic> json) =>
    PostGame(phase: $enumDecode(_$PostGamePhaseEnumMap, json['phase']));

Map<String, dynamic> _$PostGameToJson(PostGame instance) => <String, dynamic>{
  'phase': _$PostGamePhaseEnumMap[instance.phase]!,
};

const _$PostGamePhaseEnumMap = {
  PostGamePhase.honor: 'honor',
  PostGamePhase.statistics: 'statistics',
};

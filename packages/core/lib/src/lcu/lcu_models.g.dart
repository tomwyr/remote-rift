// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lcu_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameflowSession _$GameflowSessionFromJson(Map<String, dynamic> json) =>
    GameflowSession(
      gameData: GameflowGameData.fromJson(
        json['gameData'] as Map<String, dynamic>,
      ),
      map: json['map'] == null
          ? null
          : GameflowMap.fromJson(json['map'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameflowSessionToJson(GameflowSession instance) =>
    <String, dynamic>{
      'gameData': instance.gameData.toJson(),
      'map': instance.map?.toJson(),
    };

GameflowGameData _$GameflowGameDataFromJson(Map<String, dynamic> json) =>
    GameflowGameData(
      queue: GameflowQueue.fromJson(json['queue'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$GameflowGameDataToJson(GameflowGameData instance) =>
    <String, dynamic>{'queue': instance.queue.toJson()};

GameflowQueue _$GameflowQueueFromJson(Map<String, dynamic> json) =>
    GameflowQueue(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String,
      gameMode: json['gameMode'] as String,
    );

Map<String, dynamic> _$GameflowQueueToJson(GameflowQueue instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'gameMode': instance.gameMode,
    };

GameflowMap _$GameflowMapFromJson(Map<String, dynamic> json) =>
    GameflowMap(id: (json['id'] as num?)?.toInt());

Map<String, dynamic> _$GameflowMapToJson(GameflowMap instance) =>
    <String, dynamic>{'id': instance.id};

PreEndOfGameSequenceEvent _$PreEndOfGameSequenceEventFromJson(
  Map<String, dynamic> json,
) => PreEndOfGameSequenceEvent(name: json['name'] as String);

Map<String, dynamic> _$PreEndOfGameSequenceEventToJson(
  PreEndOfGameSequenceEvent instance,
) => <String, dynamic>{'name': instance.name};

HonorBallot _$HonorBallotFromJson(Map<String, dynamic> json) => HonorBallot(
  gameId: (json['gameId'] as num).toInt(),
  eligibleAllies: (json['eligibleAllies'] as List<dynamic>)
      .map((e) => HonorCandidate.fromJson(e as Map<String, dynamic>))
      .toList(),
  honoredPlayers: (json['honoredPlayers'] as List<dynamic>)
      .map((e) => HonoredPlayer.fromJson(e as Map<String, dynamic>))
      .toList(),
  votePool: HonorVotePool.fromJson(json['votePool'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HonorBallotToJson(HonorBallot instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'eligibleAllies': instance.eligibleAllies.map((e) => e.toJson()).toList(),
      'honoredPlayers': instance.honoredPlayers.map((e) => e.toJson()).toList(),
      'votePool': instance.votePool.toJson(),
    };

HonorCandidate _$HonorCandidateFromJson(Map<String, dynamic> json) =>
    HonorCandidate(
      puuid: json['puuid'] as String,
      summonerName: json['summonerName'] as String,
      championName: json['championName'] as String,
    );

Map<String, dynamic> _$HonorCandidateToJson(HonorCandidate instance) =>
    <String, dynamic>{
      'puuid': instance.puuid,
      'summonerName': instance.summonerName,
      'championName': instance.championName,
    };

HonorRecognition _$HonorRecognitionFromJson(Map<String, dynamic> json) =>
    HonorRecognition(senderPuuid: json['senderPuuid'] as String);

Map<String, dynamic> _$HonorRecognitionToJson(HonorRecognition instance) =>
    <String, dynamic>{'senderPuuid': instance.senderPuuid};

EndOfGameStats _$EndOfGameStatsFromJson(Map<String, dynamic> json) =>
    EndOfGameStats(
      gameId: (json['gameId'] as num).toInt(),
      localPlayer: EndOfGamePlayer.fromJson(
        json['localPlayer'] as Map<String, dynamic>,
      ),
      teams: (json['teams'] as List<dynamic>)
          .map((e) => EndOfGameTeam.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$EndOfGameStatsToJson(EndOfGameStats instance) =>
    <String, dynamic>{
      'gameId': instance.gameId,
      'localPlayer': instance.localPlayer.toJson(),
      'teams': instance.teams.map((e) => e.toJson()).toList(),
    };

EndOfGameTeam _$EndOfGameTeamFromJson(Map<String, dynamic> json) =>
    EndOfGameTeam(
      isPlayerTeam: json['isPlayerTeam'] as bool,
      players: (json['players'] as List<dynamic>)
          .map((e) => EndOfGamePlayer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$EndOfGameTeamToJson(EndOfGameTeam instance) =>
    <String, dynamic>{
      'isPlayerTeam': instance.isPlayerTeam,
      'players': instance.players.map((e) => e.toJson()).toList(),
    };

EndOfGamePlayer _$EndOfGamePlayerFromJson(Map<String, dynamic> json) =>
    EndOfGamePlayer(
      puuid: json['puuid'] as String,
      summonerName: json['summonerName'] as String,
    );

Map<String, dynamic> _$EndOfGamePlayerToJson(EndOfGamePlayer instance) =>
    <String, dynamic>{
      'puuid': instance.puuid,
      'summonerName': instance.summonerName,
    };

HonorVote _$HonorVoteFromJson(Map<String, dynamic> json) => HonorVote(
  recipientPuuid: json['recipientPuuid'] as String,
  honorType: $enumDecode(_$HonorTypeEnumMap, json['honorType']),
);

Map<String, dynamic> _$HonorVoteToJson(HonorVote instance) => <String, dynamic>{
  'recipientPuuid': instance.recipientPuuid,
  'honorType': _$HonorTypeEnumMap[instance.honorType]!,
};

const _$HonorTypeEnumMap = {HonorType.heart: 'HEART'};

HonoredPlayer _$HonoredPlayerFromJson(Map<String, dynamic> json) =>
    HonoredPlayer(recipientPuuid: json['recipientPuuid'] as String);

Map<String, dynamic> _$HonoredPlayerToJson(HonoredPlayer instance) =>
    <String, dynamic>{'recipientPuuid': instance.recipientPuuid};

HonorVotePool _$HonorVotePoolFromJson(Map<String, dynamic> json) =>
    HonorVotePool(votes: (json['votes'] as num).toInt());

Map<String, dynamic> _$HonorVotePoolToJson(HonorVotePool instance) =>
    <String, dynamic>{'votes': instance.votes};

ChampSelectSession _$ChampSelectSessionFromJson(Map<String, dynamic> json) =>
    ChampSelectSession(
      localPlayerCellId: (json['localPlayerCellId'] as num?)?.toInt(),
      myTeam:
          (json['myTeam'] as List<dynamic>?)
              ?.map(
                (e) => ChampSelectPlayer.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      actions:
          (json['actions'] as List<dynamic>?)
              ?.map(
                (e) => (e as List<dynamic>)
                    .map(
                      (e) => ChampSelectActionAssignment.fromJson(
                        e as Map<String, dynamic>,
                      ),
                    )
                    .toList(),
              )
              .toList() ??
          const [],
      timer: json['timer'] == null
          ? null
          : ChampSelectTimer.fromJson(json['timer'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ChampSelectSessionToJson(ChampSelectSession instance) =>
    <String, dynamic>{
      'localPlayerCellId': instance.localPlayerCellId,
      'myTeam': instance.myTeam.map((e) => e.toJson()).toList(),
      'actions': instance.actions
          .map((e) => e.map((e) => e.toJson()).toList())
          .toList(),
      'timer': instance.timer?.toJson(),
    };

ChampSelectActionAssignment _$ChampSelectActionAssignmentFromJson(
  Map<String, dynamic> json,
) => ChampSelectActionAssignment(
  id: (json['id'] as num?)?.toInt(),
  actorCellId: (json['actorCellId'] as num?)?.toInt(),
  championId: (json['championId'] as num?)?.toInt(),
  completed: json['completed'] as bool?,
  isInProgress: json['isInProgress'] as bool?,
  type: $enumDecodeNullable(_$ChampSelectActionTypeEnumMap, json['type']),
);

Map<String, dynamic> _$ChampSelectActionAssignmentToJson(
  ChampSelectActionAssignment instance,
) => <String, dynamic>{
  'id': instance.id,
  'actorCellId': instance.actorCellId,
  'championId': instance.championId,
  'completed': instance.completed,
  'isInProgress': instance.isInProgress,
  'type': _$ChampSelectActionTypeEnumMap[instance.type],
};

const _$ChampSelectActionTypeEnumMap = {
  ChampSelectActionType.pick: 'pick',
  ChampSelectActionType.ban: 'ban',
  ChampSelectActionType.tenBansReveal: 'ten_bans_reveal',
};

ChampSelectActionUpdate _$ChampSelectActionUpdateFromJson(
  Map<String, dynamic> json,
) => ChampSelectActionUpdate(
  championId: (json['championId'] as num?)?.toInt(),
  completed: json['completed'] as bool?,
);

Map<String, dynamic> _$ChampSelectActionUpdateToJson(
  ChampSelectActionUpdate instance,
) => <String, dynamic>{
  'championId': ?instance.championId,
  'completed': ?instance.completed,
};

ChampSelectPlayer _$ChampSelectPlayerFromJson(Map<String, dynamic> json) =>
    ChampSelectPlayer(
      cellId: (json['cellId'] as num?)?.toInt(),
      championId: (json['championId'] as num?)?.toInt(),
      championPickIntent: (json['championPickIntent'] as num?)?.toInt(),
      assignedPosition: $enumDecodeNullable(
        _$ChampPositionEnumMap,
        normalizeAssignedPosition(json, 'assignedPosition'),
      ),
      spell1Id: (json['spell1Id'] as num?)?.toInt(),
      spell2Id: (json['spell2Id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ChampSelectPlayerToJson(ChampSelectPlayer instance) =>
    <String, dynamic>{
      'cellId': instance.cellId,
      'championId': instance.championId,
      'championPickIntent': instance.championPickIntent,
      'assignedPosition': instance.assignedPosition?.toJson(),
      'spell1Id': instance.spell1Id,
      'spell2Id': instance.spell2Id,
    };

const _$ChampPositionEnumMap = {
  ChampPosition.top: 'top',
  ChampPosition.jungle: 'jungle',
  ChampPosition.middle: 'middle',
  ChampPosition.bottom: 'bottom',
  ChampPosition.utility: 'utility',
};

ChampSelectMySelectionUpdate _$ChampSelectMySelectionUpdateFromJson(
  Map<String, dynamic> json,
) => ChampSelectMySelectionUpdate(
  spell1Id: (json['spell1Id'] as num?)?.toInt(),
  spell2Id: (json['spell2Id'] as num?)?.toInt(),
);

Map<String, dynamic> _$ChampSelectMySelectionUpdateToJson(
  ChampSelectMySelectionUpdate instance,
) => <String, dynamic>{
  'spell1Id': ?instance.spell1Id,
  'spell2Id': ?instance.spell2Id,
};

ChampSelectTimer _$ChampSelectTimerFromJson(Map<String, dynamic> json) =>
    ChampSelectTimer(
      phase: $enumDecodeNullable(_$ChampSelectTimerPhaseEnumMap, json['phase']),
      adjustedTimeLeftInPhase: (json['adjustedTimeLeftInPhase'] as num?)
          ?.toInt(),
    );

Map<String, dynamic> _$ChampSelectTimerToJson(ChampSelectTimer instance) =>
    <String, dynamic>{
      'phase': _$ChampSelectTimerPhaseEnumMap[instance.phase],
      'adjustedTimeLeftInPhase': instance.adjustedTimeLeftInPhase,
    };

const _$ChampSelectTimerPhaseEnumMap = {
  ChampSelectTimerPhase.planning: 'PLANNING',
  ChampSelectTimerPhase.banPick: 'BAN_PICK',
  ChampSelectTimerPhase.finalization: 'FINALIZATION',
  ChampSelectTimerPhase.gameStarting: 'GAME_STARTING',
};

ChampGridChampion _$ChampGridChampionFromJson(Map<String, dynamic> json) =>
    ChampGridChampion(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      positionsFavorited: (json['positionsFavorited'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ChampGridChampionToJson(ChampGridChampion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'positionsFavorited': instance.positionsFavorited,
    };

SummonerSpell _$SummonerSpellFromJson(Map<String, dynamic> json) =>
    SummonerSpell(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      gameModes: (json['gameModes'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$SummonerSpellToJson(SummonerSpell instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'gameModes': instance.gameModes,
    };

GameQueue _$GameQueueFromJson(Map<String, dynamic> json) => GameQueue(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  gameMode: json['gameMode'] as String,
  gameSelectCategory: json['gameSelectCategory'] as String,
  gameSelectModeGroup: json['gameSelectModeGroup'] as String,
  isEnabled: json['isEnabled'] as bool,
  isVisible: json['isVisible'] as bool,
  isCustom: json['isCustom'] as bool,
);

Map<String, dynamic> _$GameQueueToJson(GameQueue instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'gameMode': instance.gameMode,
  'gameSelectCategory': instance.gameSelectCategory,
  'gameSelectModeGroup': instance.gameSelectModeGroup,
  'isEnabled': instance.isEnabled,
  'isVisible': instance.isVisible,
  'isCustom': instance.isCustom,
};

LobbyCreateRequest _$LobbyCreateRequestFromJson(Map<String, dynamic> json) =>
    LobbyCreateRequest(queueId: (json['queueId'] as num).toInt());

Map<String, dynamic> _$LobbyCreateRequestToJson(LobbyCreateRequest instance) =>
    <String, dynamic>{'queueId': instance.queueId};

LobbyDetails _$LobbyDetailsFromJson(Map<String, dynamic> json) => LobbyDetails(
  gameConfig: LobbyGameConfig.fromJson(
    json['gameConfig'] as Map<String, dynamic>,
  ),
  localMember: json['localMember'] == null
      ? null
      : LobbyMember.fromJson(json['localMember'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LobbyDetailsToJson(LobbyDetails instance) =>
    <String, dynamic>{
      'gameConfig': instance.gameConfig.toJson(),
      'localMember': instance.localMember?.toJson(),
    };

LobbyMember _$LobbyMemberFromJson(Map<String, dynamic> json) => LobbyMember(
  firstPositionPreference: $enumDecode(
    _$LobbyPositionPreferenceEnumMap,
    normalizePositionPreference(json, 'firstPositionPreference'),
  ),
  secondPositionPreference: $enumDecode(
    _$LobbyPositionPreferenceEnumMap,
    normalizePositionPreference(json, 'secondPositionPreference'),
  ),
);

Map<String, dynamic> _$LobbyMemberToJson(LobbyMember instance) =>
    <String, dynamic>{
      'firstPositionPreference':
          _$LobbyPositionPreferenceEnumMap[instance.firstPositionPreference]!,
      'secondPositionPreference':
          _$LobbyPositionPreferenceEnumMap[instance.secondPositionPreference]!,
    };

const _$LobbyPositionPreferenceEnumMap = {
  LobbyPositionPreference.unselected: 'UNSELECTED',
  LobbyPositionPreference.fill: 'FILL',
  LobbyPositionPreference.top: 'TOP',
  LobbyPositionPreference.jungle: 'JUNGLE',
  LobbyPositionPreference.middle: 'MIDDLE',
  LobbyPositionPreference.bottom: 'BOTTOM',
  LobbyPositionPreference.utility: 'UTILITY',
};

LobbyGameConfig _$LobbyGameConfigFromJson(Map<String, dynamic> json) =>
    LobbyGameConfig(
      queueId: (json['queueId'] as num).toInt(),
      showPositionSelector: json['showPositionSelector'] as bool,
    );

Map<String, dynamic> _$LobbyGameConfigToJson(LobbyGameConfig instance) =>
    <String, dynamic>{
      'queueId': instance.queueId,
      'showPositionSelector': instance.showPositionSelector,
    };

LobbyPositionPreferences _$LobbyPositionPreferencesFromJson(
  Map<String, dynamic> json,
) => LobbyPositionPreferences(
  firstPreference: $enumDecode(
    _$LobbyPositionPreferenceEnumMap,
    normalizePositionPreference(json, 'firstPreference'),
  ),
  secondPreference: $enumDecode(
    _$LobbyPositionPreferenceEnumMap,
    normalizePositionPreference(json, 'secondPreference'),
  ),
);

Map<String, dynamic> _$LobbyPositionPreferencesToJson(
  LobbyPositionPreferences instance,
) => <String, dynamic>{
  'firstPreference':
      _$LobbyPositionPreferenceEnumMap[instance.firstPreference]!,
  'secondPreference':
      _$LobbyPositionPreferenceEnumMap[instance.secondPreference]!,
};

MatchmakingSearch _$MatchmakingSearchFromJson(Map<String, dynamic> json) =>
    MatchmakingSearch(
      searchState: $enumDecode(
        _$MatchmakingSearchStateEnumMap,
        json['searchState'],
      ),
    );

Map<String, dynamic> _$MatchmakingSearchToJson(MatchmakingSearch instance) =>
    <String, dynamic>{
      'searchState': _$MatchmakingSearchStateEnumMap[instance.searchState]!,
    };

const _$MatchmakingSearchStateEnumMap = {
  MatchmakingSearchState.invalid: 'Invalid',
  MatchmakingSearchState.searching: 'Searching',
  MatchmakingSearchState.found: 'Found',
};

ReadyCheck _$ReadyCheckFromJson(Map<String, dynamic> json) => ReadyCheck(
  state: $enumDecode(_$ReadyCheckStateEnumMap, json['state']),
  timer: (json['timer'] as num).toDouble(),
  playerResponse: $enumDecode(
    _$ReadyCheckResponseEnumMap,
    json['playerResponse'],
  ),
);

Map<String, dynamic> _$ReadyCheckToJson(ReadyCheck instance) =>
    <String, dynamic>{
      'state': _$ReadyCheckStateEnumMap[instance.state]!,
      'timer': instance.timer,
      'playerResponse': _$ReadyCheckResponseEnumMap[instance.playerResponse]!,
    };

const _$ReadyCheckStateEnumMap = {
  ReadyCheckState.invalid: 'Invalid',
  ReadyCheckState.inProgress: 'InProgress',
};

const _$ReadyCheckResponseEnumMap = {
  ReadyCheckResponse.none: 'None',
  ReadyCheckResponse.accepted: 'Accepted',
  ReadyCheckResponse.declined: 'Declined',
};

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

const _$GameflowPhaseEnumMap = {
  GameflowPhase.none: 'None',
  GameflowPhase.lobby: 'Lobby',
  GameflowPhase.matchmaking: 'Matchmaking',
  GameflowPhase.readyCheck: 'ReadyCheck',
  GameflowPhase.champSelect: 'ChampSelect',
  GameflowPhase.inProgress: 'InProgress',
  GameflowPhase.waitingForStats: 'WaitingForStats',
  GameflowPhase.preEndOfGame: 'PreEndOfGame',
  GameflowPhase.endOfGame: 'EndOfGame',
};

const _$RuneRecommendationPositionEnumMap = {
  RuneRecommendationPosition.top: 'TOP',
  RuneRecommendationPosition.jungle: 'JUNGLE',
  RuneRecommendationPosition.middle: 'MIDDLE',
  RuneRecommendationPosition.bottom: 'BOTTOM',
  RuneRecommendationPosition.utility: 'UTILITY',
  RuneRecommendationPosition.none: 'NONE',
};

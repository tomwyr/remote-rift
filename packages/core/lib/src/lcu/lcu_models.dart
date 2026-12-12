import 'package:json_annotation/json_annotation.dart';

import 'lcu_converters.dart';

part 'lcu_models.g.dart';

@JsonEnum(alwaysCreate: true, fieldRename: .pascal)
enum GameflowPhase {
  none,
  lobby,
  matchmaking,
  readyCheck,
  champSelect,
  inProgress,
  waitingForStats,
  preEndOfGame,
  endOfGame;

  factory fromJson(String json) {
    return $enumDecode(_$GameflowPhaseEnumMap, json);
  }

  String toJson() {
    return _$GameflowPhaseEnumMap[this]!;
  }
}

@JsonSerializable()
class GameflowSession({
  required final GameflowGameData gameData,
  final GameflowMap? map,
}) {
  factory fromJson(Map<String, dynamic> json) => _$GameflowSessionFromJson(json);

  Map<String, dynamic> toJson() => _$GameflowSessionToJson(this);
}

@JsonSerializable()
class GameflowGameData({
  required final GameflowQueue queue,
}) {
  factory fromJson(Map<String, dynamic> json) => _$GameflowGameDataFromJson(json);

  Map<String, dynamic> toJson() => _$GameflowGameDataToJson(this);
}

@JsonSerializable()
class GameflowQueue({
  required final int id,
  required final String name,
  required final String description,
  required final String gameMode,
}) {
  factory fromJson(Map<String, dynamic> json) => _$GameflowQueueFromJson(json);

  Map<String, dynamic> toJson() => _$GameflowQueueToJson(this);
}

@JsonSerializable()
class GameflowMap({required final int? id}) {
  factory fromJson(Map<String, dynamic> json) => _$GameflowMapFromJson(json);

  Map<String, dynamic> toJson() => _$GameflowMapToJson(this);
}

@JsonSerializable()
class PreEndOfGameSequenceEvent({required final String name}) {
  static const honorVoteName = 'honor-vote';

  factory fromJson(Map<String, dynamic> json) => _$PreEndOfGameSequenceEventFromJson(json);

  Map<String, dynamic> toJson() => _$PreEndOfGameSequenceEventToJson(this);
}

@JsonSerializable()
class HonorBallot({
  required final int gameId,
  required final List<HonorCandidate> eligibleAllies,
  required final List<HonoredPlayer> honoredPlayers,
  required final HonorVotePool votePool,
}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorBallotFromJson(json);

  Map<String, dynamic> toJson() => _$HonorBallotToJson(this);
}

@JsonSerializable()
class HonorCandidate({
  required final String puuid,
  required final String summonerName,
  required final String championName,
}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorCandidateFromJson(json);

  Map<String, dynamic> toJson() => _$HonorCandidateToJson(this);
}

@JsonSerializable()
class HonorRecognition({required final String senderPuuid}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorRecognitionFromJson(json);

  Map<String, dynamic> toJson() => _$HonorRecognitionToJson(this);
}

@JsonSerializable()
class EndOfGameStats({
  required final int gameId,
  required final EndOfGamePlayer localPlayer,
  required final List<EndOfGameTeam> teams,
}) {
  factory fromJson(Map<String, dynamic> json) => _$EndOfGameStatsFromJson(json);

  Map<String, dynamic> toJson() => _$EndOfGameStatsToJson(this);
}

@JsonSerializable()
class EndOfGameTeam({
  required final bool isPlayerTeam,
  required final List<EndOfGamePlayer> players,
}) {
  factory fromJson(Map<String, dynamic> json) => _$EndOfGameTeamFromJson(json);

  Map<String, dynamic> toJson() => _$EndOfGameTeamToJson(this);
}

@JsonSerializable()
class EndOfGamePlayer({
  required final String puuid,
  required final String summonerName,
}) {
  factory fromJson(Map<String, dynamic> json) => _$EndOfGamePlayerFromJson(json);

  Map<String, dynamic> toJson() => _$EndOfGamePlayerToJson(this);
}

@JsonSerializable()
class HonorVote({
  required final String recipientPuuid,
  required final HonorType honorType,
}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorVoteFromJson(json);

  Map<String, dynamic> toJson() => _$HonorVoteToJson(this);
}

@JsonEnum(fieldRename: .screamingSnake)
enum HonorType { heart }

@JsonSerializable()
class HonoredPlayer({required final String recipientPuuid}) {
  factory fromJson(Map<String, dynamic> json) => _$HonoredPlayerFromJson(json);

  Map<String, dynamic> toJson() => _$HonoredPlayerToJson(this);
}

@JsonSerializable()
class HonorVotePool({required final int votes}) {
  factory fromJson(Map<String, dynamic> json) => _$HonorVotePoolFromJson(json);

  Map<String, dynamic> toJson() => _$HonorVotePoolToJson(this);
}

@JsonSerializable()
class ChampSelectSession({
  final int? localPlayerCellId,
  final List<ChampSelectPlayer> myTeam = const [],
  final List<List<ChampSelectActionAssignment>> actions = const [],
  final ChampSelectTimer? timer,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectSessionFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectSessionToJson(this);
}

@JsonSerializable()
class ChampSelectActionAssignment({
  final int? id,
  final int? actorCellId,
  final int? championId,
  final bool? completed,
  final bool? isInProgress,
  final ChampSelectActionType? type,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectActionAssignmentFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectActionAssignmentToJson(this);
}

@JsonSerializable(includeIfNull: false)
class ChampSelectActionUpdate({
  final int? championId,
  final bool? completed,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectActionUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectActionUpdateToJson(this);
}

@JsonEnum(fieldRename: .snake)
enum ChampSelectActionType { pick, ban, tenBansReveal }

@JsonSerializable()
class ChampSelectPlayer({
  final int? cellId,
  final int? championId,
  final int? championPickIntent,
  @JsonKey(readValue: normalizeAssignedPosition) final ChampPosition? assignedPosition,
  final int? spell1Id,
  final int? spell2Id,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectPlayerFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectPlayerToJson(this);
}

@JsonSerializable(includeIfNull: false)
class ChampSelectMySelectionUpdate({
  final int? spell1Id,
  final int? spell2Id,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectMySelectionUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectMySelectionUpdateToJson(this);
}

@JsonEnum(fieldRename: .snake)
enum ChampPosition {
  top,
  jungle,
  middle,
  bottom,
  utility;

  String toJson() => _$ChampPositionEnumMap[this]!;
}

@JsonSerializable()
class ChampSelectTimer({
  final ChampSelectTimerPhase? phase,
  final int? adjustedTimeLeftInPhase,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampSelectTimerFromJson(json);

  Map<String, dynamic> toJson() => _$ChampSelectTimerToJson(this);
}

@JsonEnum(fieldRename: .screamingSnake)
enum ChampSelectTimerPhase {
  planning,
  banPick,
  finalization,
  gameStarting,
}

@JsonSerializable()
class ChampGridChampion({
  final int? id,
  final String? name,
  final List<String>? positionsFavorited,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ChampGridChampionFromJson(json);

  Map<String, dynamic> toJson() => _$ChampGridChampionToJson(this);
}

@JsonSerializable()
class SummonerSpell({
  final int? id,
  final String? name,
  final List<String>? gameModes,
}) {
  factory fromJson(Map<String, dynamic> json) => _$SummonerSpellFromJson(json);

  Map<String, dynamic> toJson() => _$SummonerSpellToJson(this);
}

@JsonSerializable()
class GameQueue({
  required final int id,
  required final String name,
  required final String description,
  required final String gameMode,
  required final String gameSelectCategory,
  required final String gameSelectModeGroup,
  required final bool isEnabled,
  required final bool isVisible,
  required final bool isCustom,
}) {
  factory fromJson(Map<String, dynamic> json) => _$GameQueueFromJson(json);

  Map<String, dynamic> toJson() => _$GameQueueToJson(this);
}

@JsonSerializable()
class LobbyCreateRequest({
  required final int queueId,
}) {
  factory fromJson(Map<String, dynamic> json) => _$LobbyCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LobbyCreateRequestToJson(this);
}

@JsonSerializable()
class LobbyDetails({
  required final LobbyGameConfig gameConfig,
  final LobbyMember? localMember,
}) {
  factory fromJson(Map<String, dynamic> json) => _$LobbyDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$LobbyDetailsToJson(this);
}

@JsonSerializable()
class LobbyMember({
  @JsonKey(readValue: normalizePositionPreference)
  required final LobbyPositionPreference firstPositionPreference,
  @JsonKey(readValue: normalizePositionPreference)
  required final LobbyPositionPreference secondPositionPreference,
}) {
  factory fromJson(Map<String, dynamic> json) => _$LobbyMemberFromJson(json);

  Map<String, dynamic> toJson() => _$LobbyMemberToJson(this);
}

@JsonSerializable()
class LobbyGameConfig({
  required final int queueId,
  required final bool showPositionSelector,
}) {
  factory fromJson(Map<String, dynamic> json) => _$LobbyGameConfigFromJson(json);

  Map<String, dynamic> toJson() => _$LobbyGameConfigToJson(this);
}

@JsonSerializable()
class LobbyPositionPreferences({
  @JsonKey(readValue: normalizePositionPreference)
  required final LobbyPositionPreference firstPreference,
  @JsonKey(readValue: normalizePositionPreference)
  required final LobbyPositionPreference secondPreference,
}) {
  factory fromJson(Map<String, dynamic> json) => _$LobbyPositionPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$LobbyPositionPreferencesToJson(this);
}

@JsonEnum(fieldRename: .screamingSnake)
enum LobbyPositionPreference { unselected, fill, top, jungle, middle, bottom, utility }

class GameSelectCategory {
  static const pvp = 'kPvP';
  static const versusAi = 'kVersusAI';
}

class GameSelectModeGroup {
  static const summonersRift = 'kSummonersRift';
  static const aram = 'kARAM';
  static const alternativeLeagueGameModes = 'kAlternativeLeagueGameModes';
  static const teamfightTactics = 'kTeamfightTactics';
}

@JsonSerializable()
class MatchmakingSearch({
  required final MatchmakingSearchState searchState,
}) {
  factory fromJson(Map<String, dynamic> json) => _$MatchmakingSearchFromJson(json);

  Map<String, dynamic> toJson() => _$MatchmakingSearchToJson(this);
}

@JsonEnum(fieldRename: .pascal)
enum MatchmakingSearchState { invalid, searching, found }

@JsonSerializable()
class ReadyCheck({
  required final ReadyCheckState state,
  required final double timer,
  required final ReadyCheckResponse playerResponse,
}) {
  factory fromJson(Map<String, dynamic> json) => _$ReadyCheckFromJson(json);

  Map<String, dynamic> toJson() => _$ReadyCheckToJson(this);
}

@JsonEnum(fieldRename: .pascal)
enum ReadyCheckState { invalid, inProgress }

@JsonEnum(fieldRename: .pascal)
enum ReadyCheckResponse { none, accepted, declined }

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

@JsonEnum(alwaysCreate: true, fieldRename: .screamingSnake)
enum RuneRecommendationPosition {
  top,
  jungle,
  middle,
  bottom,
  utility,
  none;

  factory fromJson(String json) {
    if (json.isEmpty) return .none;
    return $enumDecode(_$RuneRecommendationPositionEnumMap, json);
  }

  String toJson() => _$RuneRecommendationPositionEnumMap[this]!;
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

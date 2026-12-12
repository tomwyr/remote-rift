import 'package:remote_rift_logging/remote_rift_logging.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';
import 'package:time/time.dart';

import 'common/http_client.dart';
import 'diagnostic_events.dart';
import 'game_data_store.dart';
import 'game_client/game_client_launcher.dart';
import 'lcu/lcu_api_client.dart';
import 'lcu/lcu_connection.dart';
import 'lcu/lcu_models.dart' as lcu;
import 'mappers/champion_select.dart';
import 'mappers/honor.dart';
import 'mappers/lobby_role_preferences.dart';
import 'mappers/queue.dart';
import 'mappers/rune_set.dart';
import 'models/champ_select_action.dart';
import 'models/champion.dart';
import 'models/honor.dart';
import 'models/queue.dart';
import 'models/response.dart';
import 'models/rune_set.dart';
import 'models/session.dart';
import 'models/state.dart';
import 'models/status.dart';
import 'ready_check_timer.dart';

class RemoteRiftConnector._init({
  required final LcuApiClient _lcuApi,
  required final GameDataStore _gameDataStore,
  required final GameClientLauncher _gameClientLauncher,
  required final AppLogger _logger,
}) {
  factory({
    LcuConnection? lcuConnection,
    GameClientLauncher? gameClientLauncher,
    AppLogger? logger,
  }) {
    final lcuApi = LcuApiClient(
      lcuConnection: lcuConnection ?? LcuConnection(),
      httpClient: ClientFactory.noCertificateVerification(),
    );
    return RemoteRiftConnector._init(
      lcuApi: lcuApi,
      gameDataStore: GameDataStore(lcuApi: lcuApi),
      gameClientLauncher: gameClientLauncher ?? GameClientLauncher(),
      logger: logger ?? .mute(),
    );
  }

  ReadyCheckTimer? _readyCheckTimer;

  Stream<RemoteRiftResponse<RemoteRiftStatus>> getStatusStream() async* {
    await for (var _ in _tickStream(seconds: 1)) {
      yield await _runCatching(getStatus);
    }
  }

  Future<RemoteRiftStatus> getStatus() async {
    await _lcuApi.getApplicationName();
    return .ready;
  }

  Future<void> launchGameClient() async {
    await _gameClientLauncher.launch();
  }

  Stream<RemoteRiftSession> getCurrentSessionStream() async* {
    RemoteRiftSession? previousSession;
    await for (var _ in _tickStream(seconds: 1)) {
      try {
        final session = await _getCurrentSession(trackTimer: true);
        if (session != previousSession) {
          yield session;
          previousSession = session;
        }
      } catch (error) {
        if (error case LcuConnectionError() || LcuApiClientError()) {
          previousSession = null;
          continue;
        }
        rethrow;
      }
    }
  }

  Future<void> createLobby({required int queueId}) async {
    if (await _getCurrentState() case PreGame()) {
      await _lcuApi.createLobby(queueId: queueId);
    } else {
      throw RemoteRiftStateError.notPreGame;
    }
  }

  Future<void> leaveLobby() async {
    if (await _getCurrentState() case Lobby(state: .idle)) {
      await _lcuApi.deleteLobby();
    } else {
      throw RemoteRiftStateError.notIdleState;
    }
  }

  Future<HonorBallot> getHonorBallot() async {
    await _requireHonor();
    final ballot = await _lcuApi.getHonorBallot();
    return ballot.toHonorBallot();
  }

  Future<ReceivedHonors> getReceivedHonors() async {
    final phase = await _lcuApi.getGameflowPhase();
    if (phase != .preEndOfGame && phase != .endOfGame) {
      throw RemoteRiftStateError.notPostGame;
    }

    if (phase == .preEndOfGame) {
      final event = await _lcuApi.getCurrentSequenceEvent();
      if (event?.name != lcu.PreEndOfGameSequenceEvent.honorVoteName) {
        throw RemoteRiftStateError.notPostGame;
      }
    }

    final stats = await _lcuApi.getEndOfGameStats();
    final recognition = await _lcuApi.getHonorRecognition();
    return stats.toReceivedHonors(recognition);
  }

  Future<void> honorTeammate(HonorTeammateInput input) async {
    try {
      final ballot = await getHonorBallot();
      if (input.gameId != ballot.gameId) {
        throw RemoteRiftStateError.honorBallotChanged;
      }
      if (!ballot.canHonor(input.recipientId)) {
        throw RemoteRiftStateError.honorVoteUnavailable;
      }
      await _lcuApi.honorPlayer(input.recipientId);
    } catch (error) {
      _logger.honorTeammateCompleted(error);
      rethrow;
    }
    _logger.honorTeammateCompleted();
  }

  Future<void> continueFromHonor() async {
    try {
      await _requireHonor();
      await _lcuApi.submitHonorBallot();
    } catch (error) {
      _logger.continueFromHonorCompleted(error);
      rethrow;
    }
    _logger.continueFromHonorCompleted();
  }

  Future<void> playAgain() async {
    try {
      if (await _lcuApi.getGameflowPhase() != .endOfGame) {
        throw RemoteRiftStateError.notStatistics;
      }
      await _lcuApi.playAgain();
    } catch (error) {
      _logger.playAgainCompleted(error);
      rethrow;
    }
    _logger.playAgainCompleted();
  }

  Future<void> updateLobbyRolePreferences({
    required ChampionPosition first,
    required ChampionPosition second,
  }) async {
    if (first == second) throw RemoteRiftStateError.invalidRolePreferences;
    if (await _lcuApi.getGameflowPhase() != .lobby) {
      throw RemoteRiftStateError.notIdleState;
    }

    final lobby = await _lcuApi.getLobby();
    if (lobby == null) {
      throw RemoteRiftStateError.notIdleState;
    }
    if (!lobby.gameConfig.showPositionSelector) {
      throw RemoteRiftStateError.rolePreferencesUnavailable;
    }

    final firstPreference = first.toLcuLobbyPositionPreference();
    final secondPreference = second.toLcuLobbyPositionPreference();
    final preferences = lcu.LobbyPositionPreferences(
      firstPreference: firstPreference,
      secondPreference: secondPreference,
    );
    await _lcuApi.updateLocalMemberPositionPreferences(preferences);
  }

  Future<void> searchMatch() async {
    if (await _getCurrentState() case Lobby(state: .idle)) {
      await _lcuApi.startMatchmakingSearch();
    } else {
      throw RemoteRiftStateError.notIdleState;
    }
  }

  Future<void> stopMatchSearch() async {
    if (await _getCurrentState() case Lobby(state: .searching)) {
      await _lcuApi.stopMatchmakingSearch();
    } else {
      throw RemoteRiftStateError.notSearchingState;
    }
  }

  Future<void> acceptMatch() async {
    if (await _getCurrentState() case Found(state: .pending)) {
      await _lcuApi.acceptReadyCheck();
    } else {
      throw RemoteRiftStateError.notPendingState;
    }
  }

  Future<void> declineMatch() async {
    if (await _getCurrentState() case Found(state: .pending)) {
      await _lcuApi.declineReadyCheck();
    } else {
      throw RemoteRiftStateError.notPendingState;
    }
  }

  Future<void> pickChampion({required int championId}) async {
    await _selectChampion(
      championId: championId,
      actionType: .pickChampion,
      lcuActionType: .pick,
    );
  }

  Future<void> banChampion({required int championId}) async {
    await _selectChampion(
      championId: championId,
      actionType: .banChampion,
      lcuActionType: .ban,
    );
  }

  Future<void> banNoChampion() async {
    await _selectChampion(
      championId: -1,
      actionType: .banChampion,
      lcuActionType: .ban,
    );
  }

  Future<void> lockInChampion() async {
    await _runChampionSelectAction(.lockInChampion, (session, player) async {
      final actionAssignment = session.activeLocalAction;
      if (actionAssignment == null || !actionAssignment.type.isPickOrBan) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      final actionId = actionAssignment.id;
      if (actionId == null) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      final championId = actionAssignment.championId;
      final isNoChampionBan = championId == -1 && actionAssignment.type == .ban;
      if (championId == null || championId <= 0 && !isNoChampionBan) {
        throw RemoteRiftStateError.championSelectActionRejected;
      }
      await _lcuApi.updateChampSelectAction(
        actionId: actionId,
        update: lcu.ChampSelectActionUpdate(championId: championId, completed: true),
      );

      final updatedSession = await _lcuApi.getChampSelectSession();
      final updatedAction = updatedSession.actionWithId(actionId);
      if (updatedAction?.completed != true) {
        throw RemoteRiftStateError.championSelectActionRejected;
      }
    });
  }

  Future<void> changeSummonerSpell({
    required int spellId,
    required ChampionSelectSummonerSpellSlot slot,
  }) async {
    try {
      await _runChampionSelectAction(.changeSummonerSpells, (session, player) async {
        final otherSpellId = switch (slot) {
          .first => player.spell2Id,
          .second => player.spell1Id,
        };
        if (spellId <= 0 || spellId == otherSpellId) {
          throw RemoteRiftStateError.championSelectActionRejected;
        }
        final update = switch (slot) {
          .first => lcu.ChampSelectMySelectionUpdate(spell1Id: spellId),
          .second => lcu.ChampSelectMySelectionUpdate(spell2Id: spellId),
        };
        await _lcuApi.updateMyChampSelectSelection(update);
      });
    } catch (error) {
      _logger.spellChangeCompleted(spellId, slot, error);
      rethrow;
    }
    _logger.spellChangeCompleted(spellId, slot);
  }

  Future<RuneSetCatalog> getChampionSelectRuneSets() async {
    if (await _lcuApi.getGameflowPhase() != .champSelect) {
      throw RemoteRiftStateError.notChampionSelect;
    }
    final session = await _lcuApi.getChampSelectSession();
    if (session.localPlayer == null) {
      throw RemoteRiftStateError.championSelectUnavailable;
    }

    final pages = await _lcuApi.getPerkPages();
    final saved = pages.toSavedRuneSetOptions();
    final recommended = await _getRuneRecommendations(session);
    return RuneSetCatalog(saved: saved, recommended: recommended);
  }

  Future<void> selectRuneSet(RuneSetSelection selection) async {
    try {
      await _runChampionSelectAction(.selectRuneSet, (session, _) async {
        switch (selection) {
          case SavedRuneSetSelection(:var pageId):
            await _lcuApi.selectPerkPage(pageId);
          case RecommendedRuneSetSelection recommended:
            await _applyRuneRecommendation(session, recommended);
        }

        final activePage = await _lcuApi.getCurrentPerkPage();
        final runeSet = activePage?.toActiveRuneSet();
        if (runeSet?.matches(selection) != true) {
          throw RemoteRiftStateError.championSelectActionRejected;
        }
      });
    } catch (error) {
      _logger.runeApplyCompleted(selection, error);
      rethrow;
    }
    _logger.runeApplyCompleted(selection);
  }

  Future<ChampionSelectCatalog> getChampionSelectCatalog() async {
    if (await _lcuApi.getGameflowPhase() != .champSelect) {
      throw RemoteRiftStateError.notChampionSelect;
    }
    final (gameflowSession, session, champions, spells) = await (
      _lcuApi.getGameflowSession(),
      _lcuApi.getChampSelectSession(),
      _lcuApi.getChampGridChampions(),
      _lcuApi.getSummonerSpells(),
    ).wait;
    if (session.localPlayer == null) {
      throw RemoteRiftStateError.championSelectUnavailable;
    }

    final catalogChampions = champions.toChampionSelectCatalogChampions();
    final gameMode = gameflowSession.gameData.queue.gameMode;
    final catalogSpells = spells
        .where((spell) => spell.gameModes?.contains(gameMode) ?? false)
        .toChampionSelectCatalogSummonerSpells();
    if (catalogChampions.isEmpty || catalogSpells.isEmpty) {
      throw RemoteRiftStateError.championSelectUnavailable;
    }
    return ChampionSelectCatalog(champions: catalogChampions, summonerSpells: catalogSpells);
  }

  Future<void> _requireHonor() async {
    final phase = await _lcuApi.getGameflowPhase();
    if (phase != .preEndOfGame) {
      throw RemoteRiftStateError.notHonor;
    }
    final event = await _lcuApi.getCurrentSequenceEvent();
    if (event?.name != lcu.PreEndOfGameSequenceEvent.honorVoteName) {
      throw RemoteRiftStateError.notHonor;
    }
  }

  Stream<void> _tickStream({required int seconds}) {
    return .periodic(seconds.seconds).startWith(null);
  }

  Future<RemoteRiftResponse<T>> _runCatching<T>(Future<T> Function() resolve) async {
    try {
      return RemoteRiftData(await resolve());
    } catch (error) {
      if (error case LcuConnectionError() || LcuApiClientError()) {
        return RemoteRiftError.unableToConnect;
      } else {
        return RemoteRiftError.unknown;
      }
    }
  }

  Future<RemoteRiftSession> getCurrentSession() async {
    return await _getCurrentSession(trackTimer: false);
  }

  Future<RemoteRiftSession> _getCurrentSession({required bool trackTimer}) async {
    var (queueName, state) = await (
      _getQueueNameOrNull(),
      _getCurrentState(trackTimer: trackTimer),
    ).waitUnwrapped;
    if (state case PreGame()) {
      // Clear the queue if the session data is out of sync with the state.
      queueName = null;
    }
    return RemoteRiftSession(queueName: queueName, state: state);
  }

  Future<String?> _getQueueNameOrNull({bool retry = false}) async {
    try {
      final session = await _lcuApi.getGameflowSession();
      final queue = session.gameData.queue;

      // Retry fetching in rare cases where session data gets desynced
      // from the state before the queue has been initialized.
      if (queue.id == -1 && !retry) {
        await 100.milliseconds.delay;
        return await _getQueueNameOrNull(retry: true);
      }

      final description = queue.description;
      return description.isNotEmpty ? description : null;
    } on LcuApiClientError catch (error) {
      if (error == .requestRejected) {
        return null;
      }
      rethrow;
    }
  }

  Future<RemoteRiftState> _getCurrentState({bool trackTimer = false}) async {
    final gameflowPhase = await _lcuApi.getGameflowPhase();
    if (trackTimer && gameflowPhase != .readyCheck) {
      _clearReadyCheckTimer();
    }
    switch (gameflowPhase) {
      case .none:
        final availableQueues = await _getAvailableQueues();
        return PreGame(availableQueues: availableQueues);

      case .lobby:
        final rolePreferences = await _getLobbyRolePreferencesOrNull();
        return Lobby(state: .idle, rolePreferences: rolePreferences);

      case .matchmaking:
        final matchmakingSearch = await _lcuApi.getMatchmakingSearch();
        return switch (matchmakingSearch.searchState) {
          .searching => Lobby(state: .searching),
          .found || .invalid => Unknown(),
        };

      case .readyCheck:
        final readyCheck = await _lcuApi.getReadyCheck();
        switch (readyCheck.state) {
          case .inProgress:
            final GameFoundState state = switch (readyCheck.playerResponse) {
              .none => .pending,
              .accepted => .accepted,
              .declined => .declined,
            };
            final timer = _getReadyCheckTimer();
            if (trackTimer) {
              timer.start(readyCheck);
            }
            return Found(
              state: state,
              answerMaxTime: timer.maxTime,
              answerTimeLeft: timer.timeLeft(readyCheck),
            );

          case .invalid:
            _clearReadyCheckTimer();
            return Unknown();
        }

      case .champSelect:
        return await _getChampionSelectState();

      case .inProgress || .waitingForStats:
        return InGame();

      case .preEndOfGame:
        final event = await _lcuApi.getCurrentSequenceEvent();
        final isHonorVote = event?.name == lcu.PreEndOfGameSequenceEvent.honorVoteName;
        // The client can show challenge, mission, and ranked celebrations before statistics.
        return isHonorVote ? PostGame(phase: .honor) : InGame();

      case .endOfGame:
        return PostGame(phase: .statistics);
    }
  }

  ReadyCheckTimer _getReadyCheckTimer() {
    return _readyCheckTimer ??= ReadyCheckTimer(lcuApi: _lcuApi);
  }

  void _clearReadyCheckTimer() {
    _readyCheckTimer?.clear();
    _readyCheckTimer = null;
  }

  Future<RemoteRiftState> _getChampionSelectState() async {
    final session = await _lcuApi.getChampSelectSession();
    final timer = session.timer;
    final phase = timer?.phase?.toChampionSelectPhase();
    final timeLeftInPhase = timer?.adjustedTimeLeftInPhase;
    if (phase == null || timeLeftInPhase == null) return Unknown();

    final player = session.localPlayer;
    final position = player?.assignedPosition?.toChampionPosition();
    final (championId, championAction) = session.isPlanning
        ? (player?.preferredChampionId, ChampionAction.pick)
        : (session.localChampionId, session.localChampionAction);
    final actionAvailability = session.toChampionSelectActionAvailability();

    final (champion, spell1, spell2, runeSet) = await (
      _gameDataStore.getChampion(championId),
      _gameDataStore.getSummonerSpell(player?.spell1Id),
      _gameDataStore.getSummonerSpell(player?.spell2Id),
      _getRuneSet(),
    ).wait;

    return ChampionSelect(
      phase: phase,
      turn: session.currentTurn,
      timeLeft: timeLeftInPhase.milliseconds,
      champion: champion,
      championAction: championAction,
      unavailableChampionIds: session.unavailableChampionIds,
      position: position,
      spell1: spell1,
      spell2: spell2,
      actionAvailability: actionAvailability,
      selectedChampionId: session.selectedChampionId,
      runeSet: runeSet,
    );
  }

  Future<ActiveRuneSet?> _getRuneSet() async {
    try {
      final page = await _lcuApi.getCurrentPerkPage();
      return page?.toActiveRuneSet();
    } on LcuApiClientError {
      // Keep session updates available when the active rune page cannot be read.
      return null;
    }
  }

  Future<List<RuneSetOption>> _getRuneRecommendations(lcu.ChampSelectSession session) async {
    final championId = session.selectedChampionId;
    if (championId == null) {
      _logger.runeCatalogSkipped();
      return [];
    }

    try {
      final gameflow = await _lcuApi.getGameflowSession();
      final mapId = gameflow.map?.id;
      if (mapId == null) {
        _logger.runeCatalogSkipped(championId);
        return [];
      }

      final recommendedPosition = await _lcuApi.getRecommendedPagesPosition(championId);
      final position = _resolveRunePosition(recommendedPosition, session);
      final pages = await _lcuApi.getRecommendedPerkPages(
        championId: championId,
        mapId: mapId,
        position: position,
      );
      final recommendations = pages.toRecommendedRuneSetOptions(championId: championId);
      _logger.runeCatalogLoaded(
        championId: championId,
        position: position,
        recommendedCount: recommendations.length,
      );
      return recommendations;
    } catch (error) {
      _logger.runeCatalogFailed(championId, error);
      if (error is LcuApiClientError) {
        // Saved pages are available even if the recommendation endpoints fail.
        return [];
      }
      rethrow;
    }
  }

  lcu.RuneRecommendationPosition _resolveRunePosition(
    lcu.RuneRecommendationPosition? recommendedPosition,
    lcu.ChampSelectSession session,
  ) {
    if (recommendedPosition != null && recommendedPosition != .none) {
      return recommendedPosition;
    }
    final assignedPosition = session.localPlayer?.assignedPosition;
    return assignedPosition?.toRuneRecommendationPosition() ?? .none;
  }

  Future<void> _applyRuneRecommendation(
    lcu.ChampSelectSession session,
    RecommendedRuneSetSelection selection,
  ) async {
    final championId = selection.championId;
    if (session.selectedChampionId != championId) {
      throw RemoteRiftStateError.championSelectActionRejected;
    }

    final champion = await _gameDataStore.getChampion(championId);
    if (champion == null) {
      throw RemoteRiftStateError.championSelectActionRejected;
    }
    final temporaryPage = selection.toTemporaryPerkPage(championName: champion.name);
    await _lcuApi.createTemporaryPerkPage(temporaryPage);
  }

  Future<List<GameQueue>> _getAvailableQueues() async {
    final queues = await _lcuApi.getGameQueues();
    return queues.where(GameQueueFilter.shouldDisplay).map(GameQueueMapper.fromLcu).toList();
  }

  Future<LobbyRolePreferences?> _getLobbyRolePreferencesOrNull() async {
    final lobby = await _lcuApi.getLobby();
    if (lobby == null || !lobby.gameConfig.showPositionSelector) {
      return null;
    }

    return lobby.localMember?.toLobbyRolePreferencesOrNull();
  }

  Future<void> _selectChampion({
    required int championId,
    required ChampionSelectActionType actionType,
    required lcu.ChampSelectActionType lcuActionType,
  }) async {
    try {
      await _runChampionSelectAction(actionType, (session, player) async {
        await _selectChampionInAction(
          session: session,
          championId: championId,
          actionType: actionType,
          lcuActionType: lcuActionType,
        );
      });
    } catch (error) {
      _logger.championSelectionCompleted(lcuActionType, championId, error);
      rethrow;
    }
    _logger.championSelectionCompleted(lcuActionType, championId);
  }

  Future<void> _selectChampionInAction({
    required lcu.ChampSelectSession session,
    required int championId,
    required ChampionSelectActionType actionType,
    required lcu.ChampSelectActionType lcuActionType,
  }) async {
    final isNoChampionBan = championId == -1 && actionType == .banChampion;
    if (championId <= 0 && !isNoChampionBan) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final isPlanningPick = session.isPlanning && lcuActionType == .pick;
    final actionAssignment = isPlanningPick
        ? session.pendingLocalPickAction
        : session.activeLocalAction;
    if (actionAssignment == null || actionAssignment.type != lcuActionType) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final actionId = actionAssignment.id;
    if (actionId == null) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final update = lcu.ChampSelectActionUpdate(championId: championId, completed: false);
    await _lcuApi.updateChampSelectAction(actionId: actionId, update: update);

    final updatedSession = await _lcuApi.getChampSelectSession();
    if (updatedSession.actionWithId(actionId)?.championId != championId) {
      throw RemoteRiftStateError.championSelectActionRejected;
    }
  }

  Future<void> _runChampionSelectAction(
    ChampionSelectActionType actionType,
    _ChampionSelectAction execute,
  ) async {
    try {
      final phase = await _lcuApi.getGameflowPhase();
      if (phase != .champSelect) {
        throw RemoteRiftStateError.notChampionSelect;
      }

      final session = await _lcuApi.getChampSelectSession();
      final player = session.localPlayer;
      if (player == null) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      final availability = session.toChampionSelectActionAvailability();
      if (!availability.allows(actionType)) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      await execute(session, player);
    } on LcuApiClientError catch (error) {
      if (error == .requestRejected) {
        throw RemoteRiftStateError.championSelectActionRejected;
      }
      rethrow;
    }
  }
}

enum RemoteRiftStateError implements Exception {
  notPreGame,
  notIdleState,
  notSearchingState,
  notPendingState,
  notChampionSelect,
  notHonor,
  notPostGame,
  notStatistics,
  honorBallotChanged,
  honorVoteUnavailable,
  championSelectUnavailable,
  championSelectActionUnavailable,
  championSelectActionRejected,
  rolePreferencesUnavailable,
  invalidRolePreferences,
}

typedef _ChampionSelectAction = Future<void> Function(
  lcu.ChampSelectSession,
  lcu.ChampSelectPlayer,
);

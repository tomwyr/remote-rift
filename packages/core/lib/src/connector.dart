import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:remote_rift_logging/remote_rift_logging.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';
import 'package:time/time.dart';

import 'common/http_client.dart';
import 'diagnostic_events.dart';
import 'game_data_store.dart';
import 'game_client/game_client_launcher.dart';
import 'lcu/lcu_api_client.dart';
import 'lcu/lcu_api_client_error.dart';
import 'lcu/lcu_connection.dart';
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
import 'models/swap.dart';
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
    return ._init(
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
    await _lcuApi.run((api) => api.getApplicationName());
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
          _logger.sessionWatchInterrupted(previousSession, error);
          previousSession = null;
          continue;
        }
        rethrow;
      }
    }
  }

  Future<void> createLobby({required int queueId}) async {
    if (await _getCurrentState() case PreGame()) {
      final request = lcu.LolLobbyLobbyChangeGameDto(queueId: queueId);
      await _lcuApi.run((api) => api.createLobby(body: request));
    } else {
      throw RemoteRiftStateError.notPreGame;
    }
  }

  Future<void> leaveLobby() async {
    if (await _getCurrentState() case Lobby(state: .idle)) {
      await _lcuApi.run((api) => api.deleteLobby());
    } else {
      throw RemoteRiftStateError.notIdleState;
    }
  }

  Future<HonorBallot> getHonorBallot() async {
    await _requireHonor();
    final ballot = await _lcuApi.run((api) => api.getHonorBallot());
    return ballot.toHonorBallot();
  }

  Future<ReceivedHonors> getReceivedHonors() async {
    final phase = await _lcuApi.run((api) => api.getGameflowPhase());
    if (phase != .preEndOfGame && phase != .endOfGame) {
      throw RemoteRiftStateError.notPostGame;
    }

    if (phase == .preEndOfGame) {
      final event = await _lcuApi.run((api) => api.getCurrentSequenceEvent());
      if (event?.isHonorVote != true) {
        throw RemoteRiftStateError.notPostGame;
      }
    }

    final stats = await _lcuApi.run((api) => api.getEndOfGameStats());
    final recognition = await _lcuApi.run((api) => api.getHonorRecognition());
    final honors = stats.toReceivedHonors(recognition);
    _logger.receivedHonorsSnapshot(recognition, honors);
    return honors;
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
      final request = lcu.LolHonorV2ApiHonorPlayerServerRequestV3(
        recipientPuuid: input.recipientId,
        honorType: 'HEART',
      );
      await _lcuApi.run((api) => api.honorPlayer(body: request));
    } catch (error) {
      _logger.honorTeammateCompleted(error);
      rethrow;
    }
    _logger.honorTeammateCompleted();
  }

  Future<void> continueFromHonor() async {
    try {
      await _requireHonor();
      await _lcuApi.run((api) => api.submitHonorBallot());
    } catch (error) {
      _logger.continueFromHonorCompleted(error);
      rethrow;
    }
    _logger.continueFromHonorCompleted();
  }

  Future<void> playAgain() async {
    try {
      if (await _lcuApi.run((api) => api.getGameflowPhase()) != .endOfGame) {
        throw RemoteRiftStateError.notStatistics;
      }
      await _lcuApi.run((api) => api.playAgain());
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
    if (await _lcuApi.run((api) => api.getGameflowPhase()) != .lobby) {
      throw RemoteRiftStateError.notIdleState;
    }

    final lobby = await _lcuApi.run((api) => api.getLobby());
    if (lobby == null) {
      throw RemoteRiftStateError.notIdleState;
    }
    if (!lobby.supportsRolePreferences) {
      throw RemoteRiftStateError.rolePreferencesUnavailable;
    }

    final firstPreference = first.toLcuLobbyPositionPreference();
    final secondPreference = second.toLcuLobbyPositionPreference();
    final request = lcu.LolLobbyLobbyPositionPreferences(
      firstPreference: firstPreference,
      secondPreference: secondPreference,
    );
    await _lcuApi.run((api) => api.updateLocalMemberPositionPreferences(body: request));
  }

  Future<void> searchMatch() async {
    if (await _getCurrentState() case Lobby(state: .idle)) {
      await _lcuApi.run((api) => api.startMatchmakingSearch());
    } else {
      throw RemoteRiftStateError.notIdleState;
    }
  }

  Future<void> stopMatchSearch() async {
    if (await _getCurrentState() case Lobby(state: .searching)) {
      await _lcuApi.run((api) => api.stopMatchmakingSearch());
    } else {
      throw RemoteRiftStateError.notSearchingState;
    }
  }

  Future<void> acceptMatch() async {
    if (await _getCurrentState() case Found(state: .pending)) {
      await _lcuApi.run((api) => api.acceptReadyCheck());
    } else {
      throw RemoteRiftStateError.notPendingState;
    }
  }

  Future<void> declineMatch() async {
    if (await _getCurrentState() case Found(state: .pending)) {
      await _lcuApi.run((api) => api.declineReadyCheck());
    } else {
      throw RemoteRiftStateError.notPendingState;
    }
  }

  Future<void> pickChampion({required int championId}) async {
    await _selectChampion(
      championId: championId,
      actionType: .pickChampion,
      championAction: .pick,
    );
  }

  Future<void> banChampion({required int championId}) async {
    await _selectChampion(
      championId: championId,
      actionType: .banChampion,
      championAction: .ban,
    );
  }

  Future<void> banNoChampion() async {
    await _selectChampion(
      championId: -1,
      actionType: .banChampion,
      championAction: .ban,
    );
  }

  Future<void> lockInChampion() async {
    await _runChampionSelectAction(.lockInChampion, (session, player) async {
      final actionAssignment = session.activeLocalAction;
      final action = actionAssignment?.championAction;
      if (actionAssignment == null || action == null) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      final actionId = actionAssignment.id;
      if (actionId == null) {
        throw RemoteRiftStateError.championSelectActionUnavailable;
      }
      final championId = actionAssignment.championId;
      final isNoChampionBan = championId == -1 && action == .ban;
      if (championId == null || championId <= 0 && !isNoChampionBan) {
        throw RemoteRiftStateError.championSelectActionRejected;
      }
      final update = lcu.TeamBuilderDirectChampSelectAction(
        championId: championId,
        completed: true,
      );
      await _lcuApi.run((api) => api.updateChampSelectAction(id: actionId, body: update));

      final updatedSession = await _lcuApi.run((api) => api.getChampSelectSession());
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
          .first => lcu.TeamBuilderDirectChampSelectMySelection(spell1Id: spellId),
          .second => lcu.TeamBuilderDirectChampSelectMySelection(spell2Id: spellId),
        };
        await _lcuApi.run((api) => api.updateMyChampSelectSelection(body: update));
      });
    } catch (error) {
      _logger.spellChangeCompleted(spellId, slot, error);
      rethrow;
    }
    _logger.spellChangeCompleted(spellId, slot);
  }

  Future<RuneSetCatalog> getChampionSelectRuneSets() async {
    if (await _lcuApi.run((api) => api.getGameflowPhase()) != .champSelect) {
      throw RemoteRiftStateError.notChampionSelect;
    }
    final session = await _lcuApi.run((api) => api.getChampSelectSession());
    if (session.localPlayer == null) {
      throw RemoteRiftStateError.championSelectUnavailable;
    }

    final pages = await _lcuApi.run((api) => api.getPerkPages());
    final saved = pages.toSavedRuneSetOptions();
    final recommended = await _getRuneRecommendations(session);
    return RuneSetCatalog(saved: saved, recommended: recommended);
  }

  Future<void> respondToSwap(SwapResponseInput input) async {
    try {
      await _runChampionSelectAction(.respondToSwap, (session, _) async {
        final request = session.incomingSwaps
            .where((swap) => swap.swapKey == (input.type, input.id))
            .firstOrNull;
        if (request == null) {
          throw RemoteRiftStateError.championSelectActionUnavailable;
        }

        await _lcuApi.run(
          (api) => switch ((request.type, input.decision)) {
            (.pickOrder, .accept) => api.acceptPickOrderSwap(id: request.id),
            (.pickOrder, .decline) => api.declinePickOrderSwap(id: request.id),
            (.role, .accept) => api.acceptPositionSwap(id: request.id),
            (.role, .decline) => api.declinePositionSwap(id: request.id),
          },
        );
      });
    } catch (error) {
      _logger.swapResponseCompleted(input, error);
      rethrow;
    }
    _logger.swapResponseCompleted(input);
  }

  Future<void> selectRuneSet(RuneSetSelection selection) async {
    try {
      await _runChampionSelectAction(.selectRuneSet, (session, _) async {
        switch (selection) {
          case SavedRuneSetSelection(:var pageId):
            await _lcuApi.run((api) => api.selectPerkPage(body: pageId));
          case RecommendedRuneSetSelection recommended:
            await _applyRuneRecommendation(session, recommended);
        }

        final activePage = await _lcuApi.run((api) => api.getCurrentPerkPage());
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
    if (await _lcuApi.run((api) => api.getGameflowPhase()) != .champSelect) {
      throw RemoteRiftStateError.notChampionSelect;
    }
    final (gameflowSession, session, champions, spells) = await (
      _lcuApi.run((api) => api.getGameflowSession()),
      _lcuApi.run((api) => api.getChampSelectSession()),
      _lcuApi.run((api) => api.getChampGridChampions()),
      _lcuApi.run((api) => api.getSummonerSpells()),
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
    final phase = await _lcuApi.run((api) => api.getGameflowPhase());
    if (phase != .preEndOfGame) {
      throw RemoteRiftStateError.notHonor;
    }
    final event = await _lcuApi.run((api) => api.getCurrentSequenceEvent());
    if (event?.isHonorVote != true) {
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
      final session = await _lcuApi.run((api) => api.getGameflowSession());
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
    final gameflowPhase = await _lcuApi.run((api) => api.getGameflowPhase());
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
        final matchmakingSearch = await _lcuApi.run((api) => api.getMatchmakingSearch());
        return switch (matchmakingSearch.searchState) {
          .searching => Lobby(state: .searching),
          .invalid ||
          .abandonedLowPriorityQueue ||
          .canceled ||
          .found ||
          .error ||
          .serviceError ||
          .serviceShutdown => Unknown(),
        };

      case .readyCheck:
        final readyCheck = await _lcuApi.run((api) => api.getReadyCheck());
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

          case .invalid || .everyoneReady || .strangerNotReady || .partyNotReady || .error:
            _clearReadyCheckTimer();
            return Unknown();
        }

      case .champSelect:
        return await _getChampionSelectState();

      case .inProgress || .waitingForStats:
        return InGame();

      case .preEndOfGame:
        final event = await _lcuApi.run((api) => api.getCurrentSequenceEvent());
        final isHonorVote = event?.isHonorVote == true;
        // The client can show challenge, mission, and ranked celebrations before statistics.
        return isHonorVote ? PostGame(phase: .honor) : InGame();

      case .endOfGame:
        return PostGame(phase: .statistics);

      case .checkedIntoTournament ||
          .gameStart ||
          .failedToLaunch ||
          .reconnect ||
          .terminatedInError:
        return Unknown();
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
    final session = await _lcuApi.run((api) => api.getChampSelectSession());
    final timer = session.timer;
    final phase = timer?.toChampionSelectPhase();
    final timeLeftInPhase = timer?.adjustedTimeLeftInPhase;
    if (phase == null || timeLeftInPhase == null) {
      _logger.incomingSwapContracts(session, null);
      return Unknown();
    }

    final player = session.localPlayer;
    final position = player?.toChampionPosition();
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

    final swaps = session.incomingSwaps;
    _logger.incomingSwapContracts(session, swaps);

    return ChampionSelect(
      phase: phase,
      turn: session.currentTurn,
      timeLeft: timeLeftInPhase.milliseconds,
      champion: champion,
      championAction: championAction,
      swaps: swaps,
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
      final page = await _lcuApi.run((api) => api.getCurrentPerkPage());
      return page?.toActiveRuneSet();
    } on LcuApiClientError {
      // Keep session updates available when the active rune page cannot be read.
      return null;
    }
  }

  Future<List<RuneSetOption>> _getRuneRecommendations(
    lcu.TeamBuilderDirectChampSelectSession session,
  ) async {
    final championId = session.selectedChampionId;
    if (championId == null) {
      _logger.runeCatalogSkipped();
      return [];
    }

    try {
      final gameflow = await _lcuApi.run((api) => api.getGameflowSession());
      final mapId = gameflow.map?.id;
      if (mapId == null) {
        _logger.runeCatalogSkipped(championId);
        return [];
      }

      final recommendedPosition = await _lcuApi.run(
        (api) => api.getRecommendedPagesPosition(championId: championId),
      );
      final position = session.resolveRuneRecommendationPosition(recommendedPosition);
      final pages = await _lcuApi.run(
        (api) => api.getRecommendedPerkPages(
          championId: championId,
          mapId: mapId,
          position: position,
        ),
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

  Future<void> _applyRuneRecommendation(
    lcu.TeamBuilderDirectChampSelectSession session,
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
    final request = selection.toTemporaryPerkPage(championName: champion.name);
    await _lcuApi.run((api) => api.createPerkPage(body: request));
  }

  Future<List<GameQueue>> _getAvailableQueues() async {
    final queues = await _lcuApi.run((api) => api.getGameQueues());
    return queues.where(GameQueueFilter.shouldDisplay).map(GameQueueMapper.fromLcu).toList();
  }

  Future<LobbyRolePreferences?> _getLobbyRolePreferencesOrNull() async {
    final lobby = await _lcuApi.run((api) => api.getLobby());
    if (lobby == null || !lobby.supportsRolePreferences) {
      return null;
    }

    return lobby.localMember?.toLobbyRolePreferencesOrNull();
  }

  Future<void> _selectChampion({
    required int championId,
    required ChampionSelectActionType actionType,
    required ChampionAction championAction,
  }) async {
    try {
      await _runChampionSelectAction(actionType, (session, player) async {
        await _selectChampionInAction(
          session: session,
          championId: championId,
          actionType: actionType,
          championAction: championAction,
        );
      });
    } catch (error) {
      _logger.championSelectionCompleted(championAction, championId, error);
      rethrow;
    }
    _logger.championSelectionCompleted(championAction, championId);
  }

  Future<void> _selectChampionInAction({
    required lcu.TeamBuilderDirectChampSelectSession session,
    required int championId,
    required ChampionSelectActionType actionType,
    required ChampionAction championAction,
  }) async {
    final isNoChampionBan = championId == -1 && actionType == .banChampion;
    if (championId <= 0 && !isNoChampionBan) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final isPlanningPick = session.isPlanning && championAction == .pick;
    final actionAssignment = isPlanningPick
        ? session.pendingLocalPickAction
        : session.activeLocalAction;
    if (actionAssignment == null || actionAssignment.championAction != championAction) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final actionId = actionAssignment.id;
    if (actionId == null) {
      throw RemoteRiftStateError.championSelectActionUnavailable;
    }
    final update = lcu.TeamBuilderDirectChampSelectAction(championId: championId, completed: false);
    await _lcuApi.run((api) => api.updateChampSelectAction(id: actionId, body: update));

    final updatedSession = await _lcuApi.run((api) => api.getChampSelectSession());
    if (updatedSession.actionWithId(actionId)?.championId != championId) {
      throw RemoteRiftStateError.championSelectActionRejected;
    }
  }

  Future<void> _runChampionSelectAction(
    ChampionSelectActionType actionType,
    _ChampionSelectAction execute,
  ) async {
    try {
      final phase = await _lcuApi.run((api) => api.getGameflowPhase());
      if (phase != .champSelect) {
        throw RemoteRiftStateError.notChampionSelect;
      }

      final session = await _lcuApi.run((api) => api.getChampSelectSession());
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
  lcu.TeamBuilderDirectChampSelectSession,
  lcu.TeamBuilderDirectChampSelectPlayerSelection,
);

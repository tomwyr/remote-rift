import 'dart:async';

import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:remote_rift_utils/remote_rift_utils.dart';
import 'package:time/time.dart';

import 'mappers/queue.dart';
import 'simulated_champion_select.dart';
import 'simulator_queue.dart';
import 'simulator_stage.dart';

class Simulator {
  final _elapsed = Stopwatch();
  final _honorElapsed = Stopwatch();
  final _snapshots = StreamController<SimulatorSnapshot>.broadcast();
  Timer? _stageTimer;
  Timer? _countdownTicker;
  var _online = true;
  var _stage = SimulatorStage.home;
  var _stageRevision = 0;
  var _swapId = 0;
  int? _postGameId;
  var _readyCheckStatus = _ReadyCheckStatus.pending;
  var _declineNextMatch = false;
  _Lobby? _lobby;
  SimulatedChampionSelect? _championSelect;
  final _honoredPlayers = <lcu.LolHonorV2ApiHonorPlayerServerRequestV3>[];
  static const _honorVotes = 2;
  final _honorTeammates = [
    lcu.LolHonorV2EligiblePlayer(puuid: 'sim-honor-1', summonerName: 'Maple', championName: 'Ahri'),
    lcu.LolHonorV2EligiblePlayer(
      puuid: 'sim-honor-2',
      summonerName: 'Cinder',
      championName: 'Leona',
    ),
  ];

  SimulatorSnapshot get snapshot {
    return (
      online: _online,
      stage: _stage,
      queue: _lobby?.queue,
      timeLeft: _timeLeft,
      readyCheckResponse: _readyCheckStatus.playerResponse,
      canSwapPickOrder: _championSelect?.canSwapPickOrder ?? false,
      declineNextMatch: _declineNextMatch,
    );
  }

  Stream<SimulatorSnapshot> get snapshots => _snapshots.stream;

  bool get isOnline => _online;

  int get stageRevision => _stageRevision;

  lcu.LolGameflowGameflowPhase get gameflowPhase => _stage.gameflowPhase;

  lcu.LolPreEndOfGameSequenceEvent? get currentSequenceEvent {
    return _stage == .preEndOfGame ? lcu.LolPreEndOfGameSequenceEvent(name: 'honor-vote') : null;
  }

  lcu.LolHonorV2Ballot get honorBallot {
    _requireStage(.preEndOfGame);
    return lcu.LolHonorV2Ballot(
      gameId: _requirePostGame(),
      eligibleAllies: _honorTeammates,
      honoredPlayers: .unmodifiable(_honoredPlayers),
      votePool: lcu.LolHonorV2VotePool(votes: _honorVotes),
    );
  }

  List<lcu.LolHonorV2Honor> get honorRecognition {
    _requirePostGame();
    return [
      if (_honorElapsed.elapsed >= 5.seconds)
        lcu.LolHonorV2Honor(senderPuuid: _honorTeammates.first.puuid),
      if (_stage == .endOfGame && _elapsed.elapsed >= 5.seconds)
        lcu.LolHonorV2Honor(senderPuuid: _honorTeammates.last.puuid),
    ];
  }

  lcu.LolEndOfGameEndOfGameStats get endOfGameStats {
    final gameId = _requirePostGame();
    final localPlayer = lcu.LolEndOfGameEndOfGamePlayer(
      puuid: 'sim-local-player',
      summonerName: 'Player',
    );
    final team = lcu.LolEndOfGameEndOfGameTeam(
      isPlayerTeam: true,
      players: [
        localPlayer,
        for (final teammate in _honorTeammates)
          lcu.LolEndOfGameEndOfGamePlayer(
            puuid: teammate.puuid,
            summonerName: teammate.summonerName,
          ),
      ],
    );
    return lcu.LolEndOfGameEndOfGameStats(gameId: gameId, localPlayer: localPlayer, teams: [team]);
  }

  lcu.LolGameflowGameflowSession? get gameflowSession {
    final queue = _lobby?.queue;
    if (queue == null) return null;

    final gameflowQueue = queue.toLcuGameflowQueue();
    return lcu.LolGameflowGameflowSession(
      gameData: lcu.LolGameflowGameflowGameData(queue: gameflowQueue),
      map: lcu.LolGameflowGameflowGameMap(id: queue.mapId),
    );
  }

  lcu.LolLobbyLobbyDto? get lobby {
    final lobby = _lobby;
    if (lobby == null || !_hasLobbyDetails) return null;

    final queue = lobby.queue;
    final preferences = lobby.preferences;
    return lcu.LolLobbyLobbyDto(
      gameConfig: lcu.LolLobbyLobbyGameConfigDto(
        queueId: queue.id,
        showPositionSelector: queue.isDraft,
      ),
      localMember: lcu.LolLobbyLobbyParticipantDto(
        firstPositionPreference: preferences.firstPreference,
        secondPositionPreference: preferences.secondPreference,
      ),
    );
  }

  lcu.LolLobbyLobbyPositionPreferences get positionPreferences {
    final lobby = _lobby;
    if (lobby == null || !lobby.queue.isDraft || !_hasLobbyDetails) {
      throw SimulatorRequestError.invalidState;
    }
    return lobby.preferences;
  }

  lcu.LolLobbyLobbyMatchmakingSearchResource get matchmakingSearch {
    final searchState = switch (_stage) {
      .searching => lcu.LolLobbyLobbyMatchmakingSearchState.searching,
      .readyCheck => lcu.LolLobbyLobbyMatchmakingSearchState.found,
      _ => lcu.LolLobbyLobbyMatchmakingSearchState.invalid,
    };
    return lcu.LolLobbyLobbyMatchmakingSearchResource(searchState: searchState);
  }

  lcu.LolMatchmakingMatchmakingReadyCheckResource get readyCheck {
    final inProgress = _stage == .readyCheck;
    return lcu.LolMatchmakingMatchmakingReadyCheckResource(
      state: inProgress ? .inProgress : .invalid,
      timer: inProgress ? _elapsed.elapsed.inSeconds.toDouble() : 0,
      playerResponse: inProgress ? _readyCheckStatus.playerResponse : .none,
    );
  }

  lcu.TeamBuilderDirectChampSelectSession get championSelectSession {
    final (championSelect, timeLeft) = _activeChampionSelect();
    return championSelect.session(_stage, timeLeft);
  }

  List<lcu.LolPerksPerkPageResource> get perkPages {
    final (championSelect, _) = _activeChampionSelect();
    return championSelect.perkPages;
  }

  lcu.LolPerksPerkPageResource get currentPerkPage {
    final (championSelect, _) = _activeChampionSelect();
    return championSelect.currentPerkPage;
  }

  Duration? get _timeLeft {
    final duration = _stage.duration;
    return duration == null ? null : (duration - _elapsed.elapsed).nonNegative;
  }

  bool get _hasLobbyDetails {
    return switch (_stage) {
      .lobby || .searching || .readyCheck => true,
      _ => false,
    };
  }

  void setOnline(bool online) {
    if (_online == online) return;
    _online = online;
    if (!online) {
      reset();
    } else {
      _publishSnapshot();
    }
  }

  void setDeclineNextMatch(bool decline) {
    if (_declineNextMatch == decline) return;
    _declineNextMatch = decline;
    _publishSnapshot();
  }

  void reset() {
    _lobby = null;
    _championSelect = null;
    _declineNextMatch = false;
    _readyCheckStatus = .pending;
    _enter(.home);
  }

  void createLobby(SimulatorQueue queue) {
    _requireStage(.home);
    _lobby = _Lobby(queue);
    _enter(.lobby);
  }

  void leaveLobby() {
    _requireStage(.lobby);
    reset();
  }

  void submitHonorBallot() {
    _requireStage(.preEndOfGame);
    _enter(.endOfGame);
  }

  void honorPlayer(lcu.LolHonorV2ApiHonorPlayerServerRequestV3 vote) {
    _requireStage(.preEndOfGame);
    final recipient = vote.recipientPuuid;
    if (vote.honorType != 'HEART' || !_honorTeammates.any((player) => player.puuid == recipient)) {
      throw SimulatorRequestError.invalidInput;
    }
    if (_honoredPlayers.length >= _honorVotes ||
        _honoredPlayers.any((player) => player.recipientPuuid == recipient)) {
      throw SimulatorRequestError.invalidState;
    }
    _honoredPlayers.add(lcu.LolHonorV2ApiHonorPlayerServerRequestV3(recipientPuuid: recipient));
  }

  void playAgain() {
    _requireStage(.endOfGame);
    _enter(.lobby);
  }

  void updatePositionPreferences(lcu.LolLobbyLobbyPositionPreferences preferences) {
    _requireStage(.lobby);
    final lobby = _lobby;
    if (lobby == null || !lobby.queue.isDraft) throw SimulatorRequestError.invalidState;
    if (preferences.firstPreference == preferences.secondPreference) {
      throw SimulatorRequestError.invalidInput;
    }
    lobby.preferences = preferences;
  }

  void startSearch() {
    _requireStage(.lobby);
    _enter(.searching);
  }

  void stopSearch() {
    _requireStage(.searching);
    _enter(.lobby);
  }

  void answerReadyCheck(lcu.LolMatchmakingMatchmakingReadyCheckResponse response) {
    _requireStage(.readyCheck);
    if (_readyCheckStatus != .pending) throw SimulatorRequestError.invalidState;

    _readyCheckStatus = switch (response) {
      .none => throw SimulatorRequestError.invalidInput,
      .accepted when _declineNextMatch => .declinedByAnotherPlayer,
      .accepted => .accepted,
      .declined => .declined,
    };
    if (response == .accepted) {
      _declineNextMatch = false;
    }
    _stageTimer?.cancel();
    _stageTimer = Timer(2.seconds, advance);
    _publishSnapshot();
  }

  void simulateSwap(SwapScenario scenario) {
    final (draft, _) = _activeChampionSelect();
    draft.simulate(scenario, ++_swapId);
  }

  void respondToSwap(int id, {required bool pickOrder, required bool accept}) {
    final (draft, _) = _activeChampionSelect();
    if (!draft.respondToSwap(id, pickOrder: pickOrder, accept: accept)) {
      throw SimulatorRequestError.invalidState;
    }
  }

  void updateChampionAction(int id, lcu.TeamBuilderDirectChampSelectAction update) {
    final (championSelect, _) = _activeChampionSelect();
    if (!championSelect.updateAction(_stage, id, update)) {
      throw SimulatorRequestError.invalidInput;
    }
    if (update.completed == true) {
      advance();
    }
  }

  void updateChampionSelection(lcu.TeamBuilderDirectChampSelectMySelection update) {
    final (championSelect, _) = _activeChampionSelect();
    if (!championSelect.updateSelection(update)) {
      throw SimulatorRequestError.invalidInput;
    }
  }

  void selectPerkPage(int id) {
    final championSelect = _requireRuneSelection();
    if (!championSelect.selectPerkPage(id)) {
      throw SimulatorRequestError.invalidInput;
    }
  }

  void applyRecommendedPerkPage(lcu.LolPerksPerkPageResource page) {
    final championSelect = _requireRuneSelection();
    if (!championSelect.applyRecommendedPerkPage(_stage, page)) {
      throw SimulatorRequestError.invalidInput;
    }
  }

  void jumpToStage(SimulatorStage stage) {
    if (!_online || stage == _stage) return;
    if (stage == .home) {
      reset();
      return;
    }

    final lobby = _lobby ?? _Lobby(.draft);
    if (!lobby.queue.supportsStage(stage)) return;

    _lobby = lobby;
    _readyCheckStatus = .pending;
    _championSelect = null;
    if (stage.championSelectPhase != null) {
      final championSelect = SimulatedChampionSelect(lobby.queue, lobby.preferences);
      championSelect.completeTurnsBefore(stage);
      _championSelect = championSelect;
    }

    _enter(stage);
  }

  void advance() {
    switch (_stage) {
      case .home || .lobby:
        return;
      case .searching:
        _readyCheckStatus = .pending;
        _enter(.readyCheck);
      case .readyCheck:
        final status = _readyCheckStatus;
        _readyCheckStatus = .pending;
        if (_lobby case var lobby? when status == .accepted) {
          final queue = lobby.queue;
          _championSelect = SimulatedChampionSelect(queue, lobby.preferences);
          _enter(queue.isDraft ? .planning : .localPick);
        } else {
          _enter(.lobby);
        }
      case .planning:
        _enter(.localBan);
      case .localBan:
        _championSelect?.completeTurn(.localBan);
        _enter(.enemyBan);
      case .enemyBan:
        _championSelect?.completeTurn(.enemyBan);
        _enterPick(_championSelect?.firstPick ?? .teammatePick);
      case .teammatePick || .localPick:
        _championSelect?.completeTurn(_stage);
        _enter(_stage == _championSelect?.firstPick ? .enemyPick : .finalization);
      case .enemyPick:
        _championSelect?.completeTurn(.enemyPick);
        _enterPick(_championSelect?.lastPick ?? .localPick);
      case .finalization:
        _championSelect?.finalize();
        _enter(.gameStarting);
      case .gameStarting:
        _championSelect = null;
        _enter(.inGame);
      case .inGame:
        _enter(.waitingForStats);
      case .waitingForStats:
        _enter(.preEndOfGame);
      case .preEndOfGame:
        submitHonorBallot();
      case .endOfGame:
        playAgain();
    }
  }

  Future<void> close() async {
    _stageTimer?.cancel();
    _countdownTicker?.cancel();
    _elapsed.stop();
    _honorElapsed.stop();
    await _snapshots.close();
  }

  void _requireStage(SimulatorStage stage) {
    if (!_online || _stage != stage) throw SimulatorRequestError.invalidState;
  }

  int _requirePostGame() {
    if (_postGameId case var gameId? when _online) return gameId;
    throw SimulatorRequestError.invalidState;
  }

  (SimulatedChampionSelect, Duration) _activeChampionSelect() {
    if ((_championSelect, _timeLeft) case (var championSelect?, var timeLeft?) when _online) {
      return (championSelect, timeLeft);
    }
    throw SimulatorRequestError.invalidState;
  }

  SimulatedChampionSelect _requireRuneSelection() {
    final (championSelect, timeLeft) = _activeChampionSelect();
    if (timeLeft == Duration.zero) throw SimulatorRequestError.invalidState;
    return championSelect;
  }

  void _enter(SimulatorStage stage) {
    _stageTimer?.cancel();
    _countdownTicker?.cancel();
    _elapsed
      ..stop()
      ..reset();
    _stage = stage;
    _stageRevision++;
    if (stage == .preEndOfGame || stage == .endOfGame) {
      if (_postGameId == null) {
        _postGameId = _stageRevision;
        _honoredPlayers.clear();
        _honorElapsed
          ..reset()
          ..start();
      }
    } else {
      _postGameId = null;
      _honorElapsed.stop();
    }

    final duration = stage.duration;
    if (duration != null || stage == .endOfGame) {
      _elapsed.start();
    }
    if (duration != null) {
      _stageTimer = Timer(duration, _expireStage);
      _countdownTicker = .periodic(250.milliseconds, (_) => _publishSnapshot());
    }
    _publishSnapshot();
  }

  void _enterPick(SimulatorStage stage) {
    if (stage == .localPick) {
      _championSelect?.enterPick();
    }
    _enter(stage);
  }

  void _expireStage() {
    if (_stage == .localPick && _lobby?.queue.isDraft == true) {
      _championSelect = null;
      _enter(.lobby);
      return;
    }
    advance();
  }

  void _publishSnapshot() {
    _snapshots.add(snapshot);
  }
}

typedef SimulatorSnapshot = ({
  bool online,
  SimulatorStage stage,
  SimulatorQueue? queue,
  Duration? timeLeft,
  lcu.LolMatchmakingMatchmakingReadyCheckResponse readyCheckResponse,
  bool canSwapPickOrder,
  bool declineNextMatch,
});

enum SimulatorRequestError implements Exception { invalidInput, invalidState }

class _Lobby(final SimulatorQueue queue) {
  var preferences = lcu.LolLobbyLobbyPositionPreferences(
    firstPreference: 'UNSELECTED',
    secondPreference: 'UNSELECTED',
  );
}

enum _ReadyCheckStatus(final lcu.LolMatchmakingMatchmakingReadyCheckResponse playerResponse) {
  pending(.none),
  accepted(.accepted),
  declined(.declined),
  declinedByAnotherPlayer(.accepted),
}

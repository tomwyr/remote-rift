import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import 'game_catalog.dart';
import 'mappers/position.dart';
import 'simulator_queue.dart';
import 'simulator_stage.dart';

class SimulatedChampionSelect(
  SimulatorQueue queue,
  lcu.LolLobbyLobbyPositionPreferences preferences,
) {
  final _actionsByStage = queue.isDraft
      ? {
          SimulatorStage.localBan: _DraftAction(1, 0, 'ban'),
          SimulatorStage.enemyBan: _DraftAction(2, 5, 'ban'),
          SimulatorStage.teammatePick: _DraftAction(3, 1, 'pick'),
          SimulatorStage.enemyPick: _DraftAction(4, 5, 'pick'),
          SimulatorStage.localPick: _DraftAction(5, 0, 'pick'),
        }
      : {SimulatorStage.localPick: _DraftAction(1, 0, 'pick')..championId = 22};

  final _gameMode = queue.gameMode;
  final _position = queue.isDraft ? preferences.assignedPosition : null;
  var _intendedChampionId = 0;
  var _spell1Id = 4;
  var _spell2Id = queue.isDraft ? 14 : 32;
  var _currentPerkPage = savedPerkPages.first;
  lcu.LolPerksPerkPageResource? _temporaryPerkPage;

  List<lcu.LolPerksPerkPageResource> get perkPages => [...savedPerkPages, ?_temporaryPerkPage];

  lcu.LolPerksPerkPageResource get currentPerkPage => _currentPerkPage;

  lcu.TeamBuilderDirectChampSelectSession session(SimulatorStage stage, Duration remaining) {
    return lcu.TeamBuilderDirectChampSelectSession(
      localPlayerCellId: 0,
      myTeam: [
        lcu.TeamBuilderDirectChampSelectPlayerSelection(
          cellId: 0,
          championId: _lockedPick(.localPick),
          championPickIntent: _intendedChampionId,
          assignedPosition: _position,
          spell1Id: _spell1Id,
          spell2Id: _spell2Id,
        ),
        lcu.TeamBuilderDirectChampSelectPlayerSelection(
          cellId: 1,
          championId: _lockedPick(.teammatePick),
        ),
      ],
      actions: [
        for (var MapEntry(:key, :value) in _actionsByStage.entries)
          [value.toWire(isInProgress: key == stage)],
      ],
      timer: lcu.TeamBuilderDirectTeambuilderDirectTypesChampSelectTimer(
        phase: stage.championSelectPhase,
        adjustedTimeLeftInPhase: remaining.inMilliseconds,
      ),
    );
  }

  void enterPick() {
    _actionsByStage[SimulatorStage.localPick]?.championId = _isAvailable(_intendedChampionId)
        ? _intendedChampionId
        : 0;
  }

  bool updateAction(SimulatorStage stage, int id, lcu.TeamBuilderDirectChampSelectAction update) {
    final isPlanning = stage == .planning;
    final actionStage = isPlanning ? SimulatorStage.localPick : stage;
    final action = _actionsByStage[actionStage];
    if (action == null || action.actorCellId != 0 || action.id != id || action.completed) {
      return false;
    }
    if (isPlanning && update.completed == true) return false;

    final championId = update.championId ?? action.championId;
    final isNoBan = action.type == 'ban' && championId == -1;
    if (!isNoBan && !_isAvailable(championId)) return false;

    if (isPlanning) {
      _intendedChampionId = championId;
    }
    action.championId = championId;
    action.completed = update.completed ?? false;
    return true;
  }

  bool updateSelection(lcu.TeamBuilderDirectChampSelectMySelection update) {
    final firstSpell = update.spell1Id ?? _spell1Id;
    final secondSpell = update.spell2Id ?? _spell2Id;
    if (update.spell1Id == null && update.spell2Id == null) return false;
    if (firstSpell == secondSpell ||
        !_isSpellAvailable(firstSpell) ||
        !_isSpellAvailable(secondSpell)) {
      return false;
    }

    _spell1Id = firstSpell;
    _spell2Id = secondSpell;
    return true;
  }

  bool selectPerkPage(int id) {
    final page = savedPerkPages.where((page) => page.id == id).firstOrNull;
    if (page == null) return false;

    _currentPerkPage = page;
    return true;
  }

  bool applyRecommendedPerkPage(SimulatorStage stage, lcu.LolPerksPerkPageResource page) {
    final championId = _selectedChampionId(stage);
    final selectedPerkIds = page.selectedPerkIds;
    final primaryStyleId = page.primaryStyleId;
    final secondaryStyleId = page.subStyleId;
    final recommendationId = page.runeRecommendationId;
    final name = page.name;
    if (championId != page.recommendationChampionId ||
        selectedPerkIds == null ||
        primaryStyleId == null ||
        secondaryStyleId == null ||
        recommendationId == null ||
        name == null) {
      return false;
    }

    final matchesRecommendation = recommendedPerkPages(championId).any((recommendation) {
      final perks = recommendation.perks;
      return recommendation.recommendationId == recommendationId &&
          recommendation.primaryPerkStyleId == primaryStyleId &&
          recommendation.secondaryPerkStyleId == secondaryStyleId &&
          perks != null &&
          perks.length == selectedPerkIds.length &&
          perks.indexed.every((entry) => selectedPerkIds[entry.$1] == entry.$2.id);
    });
    if (!matchesRecommendation) return false;

    final temporaryPage = lcu.LolPerksPerkPageResource(
      id: 3,
      name: name,
      isTemporary: true,
      isEditable: false,
      runeRecommendationId: recommendationId,
      recommendationChampionId: championId,
    );
    _temporaryPerkPage = temporaryPage;
    _currentPerkPage = temporaryPage;
    return true;
  }

  void completeTurn(SimulatorStage stage) {
    final action = _actionsByStage[stage];
    if (action == null || action.completed) return;
    if (action.championId == 0) {
      if (stage == .localBan) {
        action.championId = -1;
      } else {
        action.championId = championNamesById.keys.firstWhere(
          (id) => id != _intendedChampionId && _isAvailable(id),
        );
      }
    }
    action.completed = true;
  }

  void completeTurnsBefore(SimulatorStage stage) {
    for (final turn in _actionsByStage.keys) {
      if (turn.index >= stage.index) return;
      completeTurn(turn);
    }
  }

  int _selectedChampionId(SimulatorStage stage) {
    final pick = _actionsByStage[SimulatorStage.localPick];
    if (pick != null && pick.championId > 0 && (stage == .localPick || pick.completed)) {
      return pick.championId;
    }
    return _intendedChampionId;
  }

  bool _isAvailable(int id) {
    return championNamesById.containsKey(id) &&
        !_actionsByStage.values.any((action) => action.completed && action.championId == id);
  }

  bool _isSpellAvailable(int id) {
    return spells.any(
      (spell) => spell.id == id && spell.gameModes?.contains(_gameMode) == true,
    );
  }

  int _lockedPick(SimulatorStage stage) {
    final action = _actionsByStage[stage];
    return action != null && action.completed ? action.championId : 0;
  }
}

class _DraftAction(final int id, final int actorCellId, final String type) {
  var championId = 0;
  var completed = false;

  lcu.TeamBuilderDirectChampSelectAction toWire({required bool isInProgress}) {
    return lcu.TeamBuilderDirectChampSelectAction(
      id: id,
      actorCellId: actorCellId,
      championId: championId,
      completed: completed,
      isInProgress: isInProgress && !completed,
      type: type,
    );
  }
}

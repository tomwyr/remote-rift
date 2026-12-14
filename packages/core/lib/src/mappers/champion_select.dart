import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import '../lcu/lcu_api_client_error.dart';
import '../models/champ_select_action.dart';
import '../models/champion.dart';
import '../models/state.dart';
import '../models/swap.dart';

extension ChampSelectSessionExtensions on lcu.TeamBuilderDirectChampSelectSession {
  List<List<lcu.TeamBuilderDirectChampSelectAction>> get _actionTurns => actions ?? const [];

  List<lcu.TeamBuilderDirectChampSelectPlayerSelection> get _alliedPlayers => myTeam ?? const [];

  List<SwapRequest> get incomingSwaps {
    final local = localPlayer;
    if (local == null) return [];

    final pickOrderRequests = [
      for (var contract in pickOrderSwaps ?? const [])
        if (_sender(contract) case (var id, var sender, var label)?)
          if ((local.pickTurn, sender.pickTurn) case (var current?, var proposed?))
            PickOrderSwap(id: id, sender: label, current: current, proposed: proposed),
    ];

    final roleRequests = [
      for (var contract in positionSwaps ?? const [])
        if (_sender(contract) case (var id, var sender, var label)?)
          if ((local.toChampionPosition(), sender.toChampionPosition()) case (
            var current?,
            var proposed?,
          ))
            RoleSwap(id: id, sender: label, current: current, proposed: proposed),
    ];

    return [...pickOrderRequests, ...roleRequests];
  }

  bool get isPlanning => timer?.toChampionSelectPhase() == .planning;

  lcu.TeamBuilderDirectChampSelectPlayerSelection? get localPlayer {
    final cellId = localPlayerCellId;
    if (cellId == null) return null;

    for (var player in _alliedPlayers) {
      if (player.cellId == cellId) return player;
    }
    return null;
  }

  lcu.TeamBuilderDirectChampSelectAction? get activeLocalAction {
    final cellId = localPlayerCellId;
    if (cellId == null) return null;

    for (var actionTurn in _actionTurns) {
      for (var action in actionTurn) {
        if (action.actorCellId == cellId &&
            action.isInProgress == true &&
            action.completed != true) {
          return action;
        }
      }
    }
    return null;
  }

  lcu.TeamBuilderDirectChampSelectAction? get pendingLocalPickAction {
    final cellId = localPlayerCellId;
    if (cellId == null) return null;

    for (var actionTurn in _actionTurns) {
      for (var action in actionTurn) {
        if (action.actorCellId == cellId &&
            action.championAction == .pick &&
            action.completed != true) {
          return action;
        }
      }
    }
    return null;
  }

  lcu.TeamBuilderDirectChampSelectAction? get activeAction {
    for (var actionTurn in _actionTurns) {
      for (var action in actionTurn) {
        if (action.isInProgress == true && action.completed != true) {
          return action;
        }
      }
    }
    return null;
  }

  ChampionSelectTurn? get currentTurn {
    final action = activeAction;
    final cellId = action?.actorCellId;
    final type = action?.championAction;
    if (cellId == null || (type != .pick && type != .ban)) {
      return null;
    }

    final playerCellId = localPlayerCellId;

    if (type == .ban) {
      final alliedCellIds = {playerCellId, for (var player in _alliedPlayers) player.cellId};
      var hasAlliedBan = false;
      var hasEnemyBan = false;
      for (var actionTurn in _actionTurns) {
        for (var action in actionTurn) {
          if (!action.isActiveBanWithActor) {
            continue;
          }
          if (alliedCellIds.contains(action.actorCellId)) {
            hasAlliedBan = true;
          } else {
            hasEnemyBan = true;
          }
          if (hasAlliedBan && hasEnemyBan) {
            return .bothTeamsBan;
          }
        }
      }
    }

    if (cellId == playerCellId) {
      return type == .ban ? .playerBan : .playerPick;
    }

    final isTeammate = _alliedPlayers.any((player) => player.cellId == cellId);
    return switch ((isTeammate, type)) {
      (true, .ban) => .teammateBan,
      (true, .pick) => .teammatePick,
      (false, .ban) => .enemyBan,
      (false, .pick) => .enemyPick,
      _ => null,
    };
  }

  lcu.TeamBuilderDirectChampSelectAction? get localChampionActionAssignment {
    if (activeLocalAction case var action?) {
      return action;
    }

    final cellId = localPlayerCellId;
    if (cellId == null) {
      return null;
    }

    for (var actionTurn in _actionTurns.reversed) {
      for (var action in actionTurn.reversed) {
        if (action.hasLockedChampionForCell(cellId)) {
          return action;
        }
      }
    }
    return null;
  }

  int? get localChampionId {
    final championId = localChampionActionAssignment?.championId;
    return championId != null && championId > 0 ? championId : null;
  }

  int? get selectedChampionId {
    final player = localPlayer;
    if (player == null) return null;

    final action = activeLocalAction;
    if (action
        case lcu.TeamBuilderDirectChampSelectAction(championAction: .pick, championId: var id?)
        when id > 0) {
      return id;
    }

    return player.preferredChampionId;
  }

  ChampionAction? get localChampionAction => localChampionActionAssignment?.championAction;

  List<int> get unavailableChampionIds {
    final championIds = <int>{};
    for (var actionTurn in _actionTurns) {
      for (var action in actionTurn) {
        if (action.bannedChampionId case var championId?) {
          championIds.add(championId);
        }
      }
    }

    final localCellId = localPlayerCellId;
    for (var player in _alliedPlayers) {
      if (player.cellId == localCellId) {
        continue;
      }
      final championId = player.preferredChampionId;
      if (championId != null) {
        championIds.add(championId);
      }
    }

    return championIds.toList();
  }

  lcu.TeamBuilderDirectChampSelectAction? actionWithId(int actionId) {
    for (var actionTurn in _actionTurns) {
      for (var action in actionTurn) {
        if (action.id == actionId) {
          return action;
        }
      }
    }
    return null;
  }

  _SwapSender? _sender(lcu.TeamBuilderDirectChampSelectSwapContract contract) {
    final id = contract.id;
    final cell = contract.cellId;
    if (contract.state != .received || id == null || cell == null || cell == localPlayerCellId) {
      return null;
    }
    final sender = _alliedPlayers.where((player) => player.cellId == cell).firstOrNull;
    if (sender == null) return null;

    final name = sender.gameName;
    final canShowName = sender.nameVisibilityType == 'VISIBLE' && name != null && name.isNotEmpty;
    final label = canShowName ? name : sender.playerAlias;
    if (label == null || label.isEmpty) return null;

    return (id, sender, label);
  }
}

extension ChampSelectActionAssignmentExtensions on lcu.TeamBuilderDirectChampSelectAction {
  ChampionAction? get championAction {
    return switch (type) {
      'pick' => .pick,
      'ban' => .ban,
      'ten_bans_reveal' || null => null,
      _ => throw LcuApiClientError.invalidResponse,
    };
  }

  bool get canLockIn {
    final championId = this.championId;
    if (id == null || championId == null) {
      return false;
    }

    return switch ((championAction, championId)) {
      (.ban, -1 || > 0) => true,
      (.pick, > 0) => true,
      _ => false,
    };
  }

  int? get bannedChampionId {
    if (championAction != .ban || completed != true) {
      return null;
    }
    if (championId case var selectedChampionId? when selectedChampionId > 0) {
      return selectedChampionId;
    }
    return null;
  }

  bool get isActiveBanWithActor {
    return championAction == .ban &&
        actorCellId != null &&
        isInProgress == true &&
        completed != true;
  }

  bool hasLockedChampionForCell(int cellId) {
    final selectedChampionId = championId;
    return actorCellId == cellId &&
        completed == true &&
        selectedChampionId != null &&
        selectedChampionId > 0;
  }
}

extension ChampSelectPlayerExtensions on lcu.TeamBuilderDirectChampSelectPlayerSelection {
  ChampionPosition? toChampionPosition() {
    return switch (assignedPosition) {
      'top' => .top,
      'jungle' => .jungle,
      'middle' => .middle,
      'bottom' => .bottom,
      'utility' => .support,
      '' || null => null,
      _ => throw LcuApiClientError.invalidResponse,
    };
  }

  int? get preferredChampionId {
    if (championId case var id? when id > 0) {
      return id;
    }
    if (championPickIntent case var intent? when intent > 0) {
      return intent;
    }
    return null;
  }
}

extension ChampSelectSessionAvailabilityMapper on lcu.TeamBuilderDirectChampSelectSession {
  ChampionSelectActionAvailability toChampionSelectActionAvailability() {
    final timeLeft = timer?.adjustedTimeLeftInPhase;
    if (localPlayer == null || timeLeft == null || timeLeft <= 0) {
      return .unavailable;
    }
    if (isPlanning) {
      return .planning;
    }

    final action = activeLocalAction;
    if (action == null) return .spells;
    final canLockIn = action.canLockIn;

    return switch (action.championAction) {
      .pick => .pick(lockInChampion: canLockIn),
      .ban => .ban(lockInChampion: canLockIn),
      _ => .spells,
    };
  }
}

extension ChampSelectTimerMapper on lcu.TeamBuilderDirectTeambuilderDirectTypesChampSelectTimer {
  ChampionSelectPhase? toChampionSelectPhase() {
    return switch (phase) {
      'PLANNING' => .planning,
      'BAN_PICK' => .banPick,
      'FINALIZATION' => .finalization,
      'GAME_STARTING' => .gameStarting,
      null => null,
      _ => throw LcuApiClientError.invalidResponse,
    };
  }
}

extension ChampGridChampionIterableMapper on Iterable<lcu.TeamBuilderDirectChampGridChampion> {
  Map<int, Champion> toChampionsById() {
    return _valuesById(map((champion) => (champion.id, champion.toChampionOrNull())));
  }

  List<ChampionSelectCatalogChampion> toChampionSelectCatalogChampions() {
    final championsByName = <String, ChampionSelectCatalogChampion>{};
    for (var champion in this) {
      final catalogChampion = champion.toChampionSelectCatalogChampionOrNull();
      if (catalogChampion == null) {
        continue;
      }
      final existing = championsByName[catalogChampion.name];
      if (existing == null || catalogChampion.id < existing.id) {
        championsByName[catalogChampion.name] = catalogChampion;
      }
    }
    return championsByName.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }
}

extension SummonerSpellIterableMapper on Iterable<lcu.SummonerSpell> {
  Map<int, SummonerSpell> toSummonerSpellsById() {
    return _valuesById(map((spell) => (spell.id, spell.toSummonerSpellOrNull())));
  }

  List<ChampionSelectCatalogSummonerSpell> toChampionSelectCatalogSummonerSpells() {
    final spellsByName = <String, ChampionSelectCatalogSummonerSpell>{};
    for (var spell in this) {
      final catalogSpell = spell.toChampionSelectCatalogSummonerSpellOrNull();
      if (catalogSpell == null) {
        continue;
      }
      final existing = spellsByName[catalogSpell.name];
      if (existing == null || catalogSpell.id < existing.id) {
        spellsByName[catalogSpell.name] = catalogSpell;
      }
    }
    return spellsByName.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }
}

extension ChampGridChampionMapper on lcu.TeamBuilderDirectChampGridChampion {
  Champion? toChampionOrNull() {
    final name = this.name;
    return name == null || name.isEmpty ? null : Champion(name: name);
  }

  ChampionSelectCatalogChampion? toChampionSelectCatalogChampionOrNull() {
    final id = this.id;
    final name = this.name;
    if (id == null || id <= 0 || name == null || name.isEmpty) {
      return null;
    }
    return ChampionSelectCatalogChampion(
      id: id,
      isFavorite: positionsFavorited?.isNotEmpty ?? false,
      name: name,
    );
  }
}

extension SummonerSpellMapper on lcu.SummonerSpell {
  SummonerSpell? toSummonerSpellOrNull() {
    final name = this.name;
    return name == null || name.isEmpty ? null : SummonerSpell(name: name);
  }

  ChampionSelectCatalogSummonerSpell? toChampionSelectCatalogSummonerSpellOrNull() {
    final id = this.id;
    final name = this.name;
    if (id == null || id <= 0 || name == null || name.isEmpty) {
      return null;
    }
    return ChampionSelectCatalogSummonerSpell(id: id, name: name);
  }
}

typedef _SwapSender = (
  int contractId,
  lcu.TeamBuilderDirectChampSelectPlayerSelection player,
  String label,
);

Map<int, T> _valuesById<T>(Iterable<(int?, T?)> values) {
  final mappedValues = <int, T>{};
  for (var (id, value) in values) {
    if (id != null && id > 0 && value != null) mappedValues[id] = value;
  }
  return mappedValues;
}

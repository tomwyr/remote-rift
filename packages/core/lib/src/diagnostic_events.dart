import 'dart:async';
import 'dart:io';

import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:remote_rift_logging/remote_rift_logging.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

import 'connector.dart';
import 'lcu/lcu_api_client_error.dart';
import 'lcu/lcu_connection.dart';
import 'mappers/champion_select.dart';
import 'models/champ_select_action.dart';
import 'models/honor.dart';
import 'models/rune_set.dart';
import 'models/session.dart';
import 'models/swap.dart';

extension SessionDiagnostics on AppLogger {
  void sessionWatchInterrupted(RemoteRiftSession? previousSession, Object error) {
    if (previousSession != null) {
      _recordOutcome('league_client.session.watch.interrupted', error: error);
    }
  }
}

extension PostGameDiagnostics on AppLogger {
  void receivedHonorsSnapshot(List<lcu.LolHonorV2Honor> recognition, ReceivedHonors honors) {
    final senderIds = {
      for (final honor in recognition)
        if (honor.senderPuuid case var id? when id.isNotEmpty) id,
    };

    record(
      'league_client.post_game.honor.received.mapped',
      .info,
      details: {
        'operation': '/post-game/honor/received',
        'recognitionCount': recognition.length,
        'recognitionWithoutSenderCount': recognition
            .where((honor) => honor.senderPuuid?.isNotEmpty != true)
            .length,
        'teammateCount': honors.teammates.length,
        'honoredByCount': honors.teammateIds.length,
        'unmatchedSenderCount': senderIds.difference(honors.teammateIds.toSet()).length,
      },
    );
  }

  void honorTeammateCompleted([Object? error]) {
    _recordOutcome('league_client.post_game.honor.completed', error: error);
  }

  void continueFromHonorCompleted([Object? error]) {
    _recordOutcome('league_client.post_game.continue.completed', error: error);
  }

  void playAgainCompleted([Object? error]) {
    _recordOutcome('league_client.post_game.play_again.completed', error: error);
  }
}

extension ChampionSelectDiagnostics on AppLogger {
  void spellChangeCompleted(int spellId, ChampionSelectSummonerSpellSlot slot, [Object? error]) {
    _recordOutcome(
      'league_client.summoner_spell.change.completed',
      error: error,
      details: {'spellId': spellId, 'slot': slot.name},
    );
  }

  void championSelectionCompleted(ChampionAction action, int championId, [Object? error]) {
    final noBan = action == .ban && championId == -1;
    _recordOutcome(
      'league_client.champion.selection.completed',
      error: error,
      details: {
        'action': noBan ? 'ban_none' : action.name,
        if (!noBan) 'championId': championId,
      },
    );
  }
}

extension RuneRecommendationDiagnostics on AppLogger {
  void runeCatalogLoaded({
    required int championId,
    required String position,
    required int recommendedCount,
  }) {
    _recordOutcome(
      _runeCatalogEvent,
      details: {
        'championId': championId,
        'position': position,
        'recommendedCount': recommendedCount,
      },
    );
  }

  void runeCatalogSkipped([int? championId]) {
    record(
      _runeCatalogEvent,
      .info,
      details: {
        'outcome': 'skipped',
        if (championId != null) 'championId': championId,
      },
    );
  }

  void runeCatalogFailed(int championId, Object error) {
    _recordOutcome(
      _runeCatalogEvent,
      error: error,
      details: {'championId': championId},
    );
  }

  void swapResponseCompleted(SwapResponseInput input, [Object? error]) {
    _recordOutcome(
      'league_client.swap.response.completed',
      error: error,
      details: {'swapType': input.type.name, 'decision': input.decision.name},
    );
  }

  void runeApplyCompleted(RuneSetSelection selection, [Object? error]) {
    if (selection case RecommendedRuneSetSelection(:var championId)) {
      _recordOutcome(
        'league_client.rune_recommendation.apply.completed',
        error: error,
        details: {'championId': championId},
      );
    }
  }
}

extension IncomingSwapDiagnostics on AppLogger {
  void incomingSwapContracts(
    lcu.TeamBuilderDirectChampSelectSession session,
    List<SwapRequest>? swaps,
  ) {
    final contractsByField = {
      'pickOrderSwaps': session.pickOrderSwaps,
      'positionSwaps': session.positionSwaps,
      'trades': session.trades,
    };

    final contractStates = {
      for (var (field, contracts) in contractsByField.records)
        field: [
          if (contracts != null)
            for (var contract in contracts) contract.state?.value,
        ],
    };
    final requestTypes = [
      if (swaps != null)
        for (var request in swaps) request.type.name,
    ];
    final receivedPickOrderContracts = [
      if (session.pickOrderSwaps case var contracts?)
        for (var contract in contracts)
          if (contract.state == .received) _pickOrderContractDetails(session, contract),
    ];
    final local = receivedPickOrderContracts.isNotEmpty ? session.localPlayer : null;

    record(
      'league_client.swap.incoming',
      swaps == null ? .warning : .info,
      details: {
        if (swaps == null) 'reason': 'session_incomplete',
        'contractStates': contractStates,
        'requestTypes': requestTypes,
        if (receivedPickOrderContracts.isNotEmpty) ...{
          'localPlayerFound': local != null,
          'localPickTurnPresent': local?.pickTurn != null,
          'receivedPickOrderContracts': receivedPickOrderContracts,
        },
      },
    );
  }

  Map<String, bool> _pickOrderContractDetails(
    lcu.TeamBuilderDirectChampSelectSession session,
    lcu.TeamBuilderDirectChampSelectSwapContract contract,
  ) {
    final cell = contract.cellId;
    final sender = switch (cell) {
      var cell? => session.myTeam?.where((player) => player.cellId == cell).firstOrNull,
      null => null,
    };

    return {
      'idPresent': contract.id != null,
      'cellPresent': cell != null,
      'cellMatchesLocalPlayer': cell != null && cell == session.localPlayerCellId,
      'senderFound': sender != null,
      if (sender != null) ...{
        'senderPickTurnPresent': sender.pickTurn != null,
        'senderNameVisible': sender.nameVisibilityType == 'VISIBLE',
        'senderNamePresent': sender.gameName?.isNotEmpty == true,
        'senderAliasPresent': sender.playerAlias?.isNotEmpty == true,
      },
    };
  }
}

const _runeCatalogEvent = 'league_client.rune_recommendation.catalog.completed';

extension on AppLogger {
  void _recordOutcome(
    String event, {
    Map<String, Object> details = const {},
    Object? error,
  }) {
    record(
      event,
      error == null ? .info : .warning,
      details: {
        ...details,
        'outcome': error == null ? 'success' : 'failure',
        if (error != null) 'failure': error.failureCode,
      },
    );
  }
}

extension on Object {
  String get failureCode => switch (this) {
    LcuConnectionError() || LcuApiClientError.unreachable => 'game_client_connection_failed',
    RemoteRiftStateError() => 'operation_rejected',
    LcuApiClientError.requestRejected => 'http_error',
    LcuApiClientError.connectionLost || SocketException() || HttpException() => 'transport',
    TimeoutException() => 'timeout',
    LcuApiClientError.invalidResponse ||
    FormatException() ||
    TypeError() ||
    ArgumentError() => 'invalid_response',
    _ => 'unexpected',
  };
}

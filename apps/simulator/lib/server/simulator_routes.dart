import 'dart:convert';
import 'dart:io';

import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../simulation/game_catalog.dart';
import '../simulation/mappers/position.dart';
import '../simulation/mappers/queue.dart';
import '../simulation/simulator.dart';
import '../simulation/simulator_queue.dart';
import 'lcu_routes.dart';

class SimulatorRoutes(final Simulator _simulator, final String _authorization) {
  Handler get handler {
    final router = Router()
      ..get(LcuRoutes.applicationName, (_) => _json('LeagueClient'))
      ..get(LcuRoutes.gameflowPhase, (_) => _json(_simulator.gameflowPhase.toJson()))
      ..get(LcuRoutes.gameflowSession, _gameflowSession)
      ..get(LcuRoutes.queues, _queues)
      ..get(LcuRoutes.lobby, (_) => _json(_simulator.lobby))
      ..post(LcuRoutes.lobby, _createLobby)
      ..delete(LcuRoutes.lobby, (_) => _perform(_simulator.leaveLobby))
      ..get(LcuRoutes.lobbyPositionPreferences, (_) => _json(_simulator.positionPreferences))
      ..put(LcuRoutes.lobbyPositionPreferences, _updatePositions)
      ..get(LcuRoutes.matchmakingSearchState, (_) => _json(_simulator.matchmakingSearch))
      ..post(LcuRoutes.matchmakingSearch, (_) => _perform(_simulator.startSearch))
      ..delete(LcuRoutes.matchmakingSearch, (_) => _perform(_simulator.stopSearch))
      ..get(LcuRoutes.readyCheck, (_) => _json(_simulator.readyCheck))
      ..post(
        LcuRoutes.acceptReadyCheck,
        (_) => _perform(() => _simulator.answerReadyCheck(.accepted)),
      )
      ..post(
        LcuRoutes.declineReadyCheck,
        (_) => _perform(() => _simulator.answerReadyCheck(.declined)),
      )
      ..get(LcuRoutes.currentSequenceEvent, (_) => _json(_simulator.currentSequenceEvent))
      ..get(LcuRoutes.honorBallot, (_) => _json(_simulator.honorBallot))
      ..get(LcuRoutes.honorRecognition, (_) => _json(_simulator.honorRecognition))
      ..get(LcuRoutes.endOfGameStats, (_) => _json(_simulator.endOfGameStats))
      ..post(LcuRoutes.honorPlayer, _honorPlayer)
      ..post(LcuRoutes.submitHonorBallot, (_) => _perform(_simulator.submitHonorBallot))
      ..post(LcuRoutes.playAgain, (_) => _perform(_simulator.playAgain))
      ..get(LcuRoutes.championSelectSession, (_) => _json(_simulator.championSelectSession))
      ..post(
        '${LcuRoutes.pickOrderSwaps}/accept',
        (Request request, String id) => _respondToSwap(id, pickOrder: true, accept: true),
      )
      ..post(
        '${LcuRoutes.pickOrderSwaps}/decline',
        (Request request, String id) => _respondToSwap(id, pickOrder: true, accept: false),
      )
      ..post(
        '${LcuRoutes.positionSwaps}/accept',
        (Request request, String id) => _respondToSwap(id, pickOrder: false, accept: true),
      )
      ..post(
        '${LcuRoutes.positionSwaps}/decline',
        (Request request, String id) => _respondToSwap(id, pickOrder: false, accept: false),
      )
      ..get(LcuRoutes.championGrid, (_) => _json(champions))
      ..get(LcuRoutes.summonerSpells, (_) => _json(spells))
      ..patch('${LcuRoutes.championSelectActions}/<id>', _updateChampionAction)
      ..patch(LcuRoutes.championSelectLocalSelection, _updateChampionSelection)
      ..get(LcuRoutes.perkPages, (_) => _json(_simulator.perkPages))
      ..post(LcuRoutes.perkPages, _applyRecommendedPerkPage)
      ..get(LcuRoutes.currentPerkPage, (_) => _json(_simulator.currentPerkPage))
      ..put(LcuRoutes.currentPerkPage, _selectPerkPage)
      ..get(LcuRoutes.recommendedPagesPosition, _recommendedPagesPosition)
      ..get(LcuRoutes.recommendedPages, _recommendedPages);

    return (request) async {
      if (request.headers[HttpHeaders.authorizationHeader] != _authorization) {
        return Response(
          HttpStatus.unauthorized,
          headers: {HttpHeaders.wwwAuthenticateHeader: 'Basic realm="League Client Simulator"'},
        );
      }

      if (!_simulator.isOnline) {
        return Response(HttpStatus.serviceUnavailable);
      }

      try {
        return await router.call(request);
      } on SimulatorRequestError catch (error) {
        return switch (error) {
          .invalidInput => .badRequest(),
          .invalidState => Response(HttpStatus.conflict),
        };
      }
    };
  }

  Response _respondToSwap(String value, {required bool pickOrder, required bool accept}) {
    final id = int.tryParse(value);
    if (id == null) return .badRequest();
    return _perform(() => _simulator.respondToSwap(id, pickOrder: pickOrder, accept: accept));
  }

  Response _gameflowSession(Request request) {
    final session = _simulator.gameflowSession;
    return session == null ? .notFound(null) : _json(session);
  }

  Response _queues(Request request) {
    final queues = [for (var queue in SimulatorQueue.values) queue.toLcuQueue()];
    return _json(queues);
  }

  Future<Response> _createLobby(Request request) async {
    return await _performWithJson(request, lcu.LolLobbyLobbyChangeGameDto.fromJson, (input) {
      final queue = SimulatorQueue.values.firstWhere(
        (queue) => queue.id == input.queueId,
        orElse: () => throw SimulatorRequestError.invalidInput,
      );
      _simulator.createLobby(queue);
    });
  }

  Future<Response> _updatePositions(Request request) async {
    return await _performWithJson(
      request,
      (Map<String, dynamic> json) =>
          lcu.LolLobbyLobbyPositionPreferences.fromJson(json).normalized(),
      _simulator.updatePositionPreferences,
    );
  }

  Future<Response> _honorPlayer(Request request) async {
    return await _performWithJson(
      request,
      lcu.LolHonorV2ApiHonorPlayerServerRequestV3.fromJson,
      _simulator.honorPlayer,
    );
  }

  Future<Response> _updateChampionAction(Request request, String id) async {
    final actionId = int.tryParse(id);
    if (actionId == null) return .badRequest();
    return await _performWithJson(
      request,
      lcu.TeamBuilderDirectChampSelectAction.fromJson,
      (update) => _simulator.updateChampionAction(actionId, update),
    );
  }

  Future<Response> _updateChampionSelection(Request request) async {
    return await _performWithJson(
      request,
      lcu.TeamBuilderDirectChampSelectMySelection.fromJson,
      _simulator.updateChampionSelection,
    );
  }

  Future<Response> _selectPerkPage(Request request) async {
    return await _performWithJson(request, (int id) => id, _simulator.selectPerkPage);
  }

  Future<Response> _applyRecommendedPerkPage(Request request) async {
    return await _performWithJson(request, (Map<String, dynamic> json) {
      if (json['isTemporary'] != true) throw SimulatorRequestError.invalidInput;
      return lcu.LolPerksPerkPageResource.fromJson(json);
    }, _simulator.applyRecommendedPerkPage);
  }

  Response _recommendedPagesPosition(Request request, String id) {
    if (!championNamesById.containsKey(int.tryParse(id))) return .badRequest();
    // Let the client fall back to the assigned role in Draft and to NONE in ARAM.
    return _json('NONE');
  }

  Response _recommendedPages(Request request, String id, String position, String mapId) {
    final championId = int.tryParse(id);
    final map = int.tryParse(mapId);
    if (championId == null ||
        map == null ||
        map != _simulator.gameflowSession?.map?.id ||
        !const {'TOP', 'JUNGLE', 'MIDDLE', 'BOTTOM', 'UTILITY', 'NONE'}.contains(position)) {
      return .badRequest();
    }

    return _json(recommendedPerkPages(championId));
  }

  Future<Response> _performWithJson<T, Json>(
    Request request,
    T Function(Json) decode,
    void Function(T) action,
  ) async {
    // A new stage can reuse the same phase and action IDs as an earlier stage.
    final revision = _simulator.stageRevision;
    final input = await _readJson(request, decode);
    if (_simulator.stageRevision != revision) {
      throw SimulatorRequestError.invalidState;
    }
    return _perform(() => action(input));
  }

  Future<T> _readJson<T, Json>(Request request, T Function(Json) decode) async {
    try {
      final body = await request.readAsString();
      final json = jsonDecode(body);
      if (json is! Json) throw SimulatorRequestError.invalidInput;
      return decode(json);
    } catch (error) {
      if (error case FormatException() || TypeError() || ArgumentError()) {
        throw SimulatorRequestError.invalidInput;
      }
      rethrow;
    }
  }

  Response _json(Object? value) {
    return .ok(
      jsonEncode(value),
      headers: {HttpHeaders.contentTypeHeader: ContentType.json.mimeType},
    );
  }

  Response _perform(void Function() action) {
    action();
    return Response(HttpStatus.noContent);
  }
}

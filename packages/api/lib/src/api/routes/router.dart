import 'dart:async';

import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../data/repository.dart';
import 'handlers.dart';

part 'route_registration.dart';

class ConnectorRoutes(
  final Router _router,
  final RemoteRiftConnector _connector,
  final ConnectorFailureObserver? _onFailure,
) {
  static Router configure(
    RemoteRiftConnector connector,
    ConnectorFailureObserver? onFailure,
  ) {
    final router = Router();
    ConnectorRoutes(router, connector, onFailure)
      ..configureService()
      ..configureGameClient()
      ..configureStatus()
      ..configureSession()
      ..configureLobby()
      ..configureQueue()
      ..configureChampSelect()
      ..configurePostGame();
    return router;
  }

  void configureService() {
    String route(String value) => '/service/$value';

    _get(route('info'), (request) async {
      final info = await ApiServiceRepository().getServiceInfo();
      return .ok(info.toJson());
    });
  }

  void configureGameClient() {
    _post('/game-client/launch', (request) async {
      await _connector.launchGameClient();
      return .noContent();
    });
  }

  void configureStatus() {
    String route(String value) => '/status/$value';

    _mountWs(route('watch'), (webSocket) async {
      await for (var status in _connector.getStatusStream()) {
        if (webSocket.status == .closed) break;
        webSocket.sink.addJson(status.sealedToJson());
      }
    });
  }

  void configureSession() {
    String route(String value) => '/session/$value';

    _mountWs(route('watch'), (webSocket) async {
      await for (var session in _connector.getCurrentSessionStream()) {
        if (webSocket.status == .closed) break;
        webSocket.sink.addJson(session.toJson());
      }
    });
  }

  void configureLobby() {
    String route(String value) => '/lobby/$value';

    _post(route('create'), (request) async {
      final queueId = request.intQueryParam('queueId');
      if (queueId == null) return .badRequest();

      await _connector.createLobby(queueId: queueId);
      return .noContent();
    });

    _post(route('leave'), (request) async {
      await _connector.leaveLobby();
      return .noContent();
    });

    _post(route('role-preferences'), (request) async {
      final input = await request.decodeBodyOrNull(RolePreferenceInput.fromJson);
      if (input == null || input.first == input.second) return .badRequest();

      await _connector.updateLobbyRolePreferences(
        first: input.first,
        second: input.second,
      );
      return .noContent();
    });
  }

  void configureQueue() {
    String route(String value) => '/queue/$value';

    _post(route('start'), (request) async {
      await _connector.searchMatch();
      return .noContent();
    });

    _post(route('stop'), (request) async {
      await _connector.stopMatchSearch();
      return .noContent();
    });

    _post(route('accept'), (request) async {
      await _connector.acceptMatch();
      return .noContent();
    });

    _post(route('decline'), (request) async {
      await _connector.declineMatch();
      return .noContent();
    });
  }

  void configureChampSelect() {
    String route(String value) => '/champ-select/$value';

    _get(route('catalog'), (request) async {
      final catalog = await _connector.getChampionSelectCatalog();
      return .ok(catalog.toJson());
    });

    _get(route('rune-sets'), (request) async {
      final catalog = await _connector.getChampionSelectRuneSets();
      return .ok(catalog.toJson());
    });

    _post(route('swap-response'), (request) async {
      final input = await request.decodeBodyOrNull(SwapResponseInput.fromJson);
      if (input == null) {
        return .badRequest();
      }

      await _connector.respondToSwap(input);
      return .noContent();
    });

    _post(route('rune-set'), (request) async {
      final selection = await request.decodeBodyOrNull(RuneSetSelection.fromJson);
      if (selection == null) {
        return .badRequest();
      }

      await _connector.selectRuneSet(selection);
      return .noContent();
    });

    _post(route('champion'), (request) async {
      final input = await request.decodeBodyOrNull(ChampionSelectChampionInput.fromJson);
      if (input == null || input.championId <= 0) {
        return .badRequest();
      }
      await switch (input.action) {
        .pick => _connector.pickChampion(championId: input.championId),
        .ban => _connector.banChampion(championId: input.championId),
      };
      return .noContent();
    });

    _post(route('ban-none'), (request) async {
      await _connector.banNoChampion();
      return .noContent();
    });

    _post(route('lock-in'), (request) async {
      await _connector.lockInChampion();
      return .noContent();
    });

    _post(route('spell'), (request) async {
      final input = await request.decodeBodyOrNull(ChangeSummonerSpellInput.fromJson);
      if (input == null || input.spellId <= 0) {
        return .badRequest();
      }
      await _connector.changeSummonerSpell(
        spellId: input.spellId,
        slot: input.slot,
      );
      return .noContent();
    });
  }

  void configurePostGame() {
    _get('/post-game/honor', (request) async {
      final ballot = await _connector.getHonorBallot();
      return .ok(ballot.toJson());
    });

    _get('/post-game/honor/received', (request) async {
      final honors = await _connector.getReceivedHonors();
      return .ok(honors.toJson());
    });

    _post('/post-game/honor', (request) async {
      final input = await request.decodeBodyOrNull(HonorTeammateInput.fromJson);
      if (input == null || input.gameId <= 0 || input.recipientId.trim().isEmpty) {
        return .badRequest();
      }

      await _connector.honorTeammate(input);
      return .noContent();
    });

    _post('/post-game/continue', (request) async {
      await _connector.continueFromHonor();
      return .noContent();
    });

    _post('/post-game/play-again', (request) async {
      await _connector.playAgain();
      return .noContent();
    });
  }
}

/// Observes failures using the registered connector operation and HTTP status.
typedef ConnectorFailureObserver = void Function(String operation, int statusCode, Object? error);

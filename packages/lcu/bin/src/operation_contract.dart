import 'swagger_document.dart';

const _lobby = '/lol-lobby/v2/lobby';
const _preferences = '$_lobby/members/localMember/position-preferences';
const _spells = '/lol-game-data/assets/v1/summoner-spells.json';
const _search = '$_lobby/matchmaking/search';
const _ready = '/lol-matchmaking/v1/ready-check';
const _session = '/lol-champ-select/v1/session';

// These endpoints can return JSON null in a successful response.
const _nullableReads = {
  _lobby,
  '/lol-pre-end-of-game/v1/currentSequenceEvent',
  '/lol-perks/v1/currentpage',
  '/lol-perks/v1/recommended-pages-position/champion/{championId}',
};

/// Maps each supported HTTP method and path to its generated Dart method name.
const appOperations = {
  ('get', '/riotclient/app-name'): 'getApplicationName',
  ('get', '/lol-gameflow/v1/gameflow-phase'): 'getGameflowPhase',
  ('get', '/lol-gameflow/v1/session'): 'getGameflowSession',

  ('get', '/lol-game-queues/v1/queues'): 'getGameQueues',
  ('get', _lobby): 'getLobby',
  ('post', _lobby): 'createLobby',
  ('delete', _lobby): 'deleteLobby',
  ('get', _preferences): 'getLocalMemberPositionPreferences',
  ('put', _preferences): 'updateLocalMemberPositionPreferences',

  ('get', '$_search-state'): 'getMatchmakingSearch',
  ('post', _search): 'startMatchmakingSearch',
  ('delete', _search): 'stopMatchmakingSearch',
  ('get', _ready): 'getReadyCheck',
  ('post', '$_ready/accept'): 'acceptReadyCheck',
  ('post', '$_ready/decline'): 'declineReadyCheck',

  ('get', _session): 'getChampSelectSession',
  ('get', '/lol-champ-select/v1/all-grid-champions'): 'getChampGridChampions',
  ('get', _spells): 'getSummonerSpells',
  ('post', '$_session/pick-order-swaps/{id}/accept'): 'acceptPickOrderSwap',
  ('post', '$_session/pick-order-swaps/{id}/decline'): 'declinePickOrderSwap',
  ('post', '$_session/position-swaps/{id}/accept'): 'acceptPositionSwap',
  ('post', '$_session/position-swaps/{id}/decline'): 'declinePositionSwap',
  ('patch', '$_session/actions/{id}'): 'updateChampSelectAction',
  ('patch', '$_session/my-selection'): 'updateMyChampSelectSelection',

  ('get', '/lol-pre-end-of-game/v1/currentSequenceEvent'): 'getCurrentSequenceEvent',
  ('get', '/lol-honor-v2/v1/ballot'): 'getHonorBallot',
  ('get', '/lol-honor-v2/v1/recognition'): 'getHonorRecognition',
  ('get', '/lol-end-of-game/v1/eog-stats-block'): 'getEndOfGameStats',
  ('post', '/lol-honor/v1/honor'): 'honorPlayer',
  ('post', '/lol-honor/v1/ballot'): 'submitHonorBallot',
  ('post', '/lol-lobby/v2/play-again'): 'playAgain',

  ('get', '/lol-perks/v1/pages'): 'getPerkPages',
  ('get', '/lol-perks/v1/currentpage'): 'getCurrentPerkPage',
  ('put', '/lol-perks/v1/currentpage'): 'selectPerkPage',
  ('get', '/lol-perks/v1/recommended-pages-position/champion/{championId}'):
      'getRecommendedPagesPosition',
  ('get', '/lol-perks/v1/recommended-pages/champion/{championId}/position/{position}/map/{mapId}'):
      'getRecommendedPerkPages',
  ('post', '/lol-perks/v1/pages'): 'createPerkPage',
};

/// Adds reads for the local position preferences and the summoner spell asset when absent.
void addMissingOperations(SwaggerObject paths, SwaggerObject definitions) {
  _addPositionPreferencesRead(paths);
  _addSummonerSpellsRead(paths, definitions);
}

void correctResponse(String method, String path, SwaggerObject responses) {
  final success = responses.entries.where((entry) => entry.key.startsWith('2')).toList();
  if (success.length != 1) {
    throw FormatException('Check successful response for $method $path');
  }

  final MapEntry(key: status, value: SwaggerObject response) = success.single;
  final schema = response['schema'];
  if (schema is! SwaggerObject && status != '204') {
    throw FormatException('Missing success schema for $method $path');
  }

  // Declare bodyless success so generated mutation methods can accept HTTP 204.
  if (method != 'get') {
    responses.putIfAbsent('204', () => {'description': 'No content'});
  }
  if (method == 'put' && path == '/lol-perks/v1/currentpage') {
    // The League Client returns an empty 201 when it selects a saved page.
    responses.putIfAbsent('201', () => {'description': 'Active rune page selected'});
  }
  if (schema is SwaggerObject && (method != 'get' || _nullableReads.contains(path))) {
    schema['x-nullable'] = true;
  }
}

void _addPositionPreferencesRead(SwaggerObject paths) {
  // The local member GET returns the resource accepted by PUT.
  final SwaggerObject preferences = paths.putIfAbsent(_preferences, () => <String, dynamic>{});
  preferences.putIfAbsent(
    'get',
    () => _successfulRead({r'$ref': '#/definitions/LolLobbyLobbyPositionPreferences'}),
  );
}

void _addSummonerSpellsRead(SwaggerObject paths, SwaggerObject definitions) {
  // The static asset is absent from the plugin routes in the reviewed snapshot.
  final SwaggerObject spells = paths.putIfAbsent(_spells, () => <String, dynamic>{});

  if (!spells.containsKey('get')) {
    definitions['SummonerSpell'] = <String, dynamic>{
      'type': 'object',
      'properties': <String, dynamic>{
        'id': {'type': 'integer'},
        'name': {'type': 'string'},
        'description': {'type': 'string'},

        'summonerLevel': {'type': 'integer'},
        'cooldown': {'type': 'number'},
        'gameModes': {
          'type': 'array',
          'items': {'type': 'string'},
        },
        'iconPath': {'type': 'string'},
      },
    };

    spells['get'] = _successfulRead({
      'type': 'array',
      'items': {r'$ref': '#/definitions/SummonerSpell'},
    });
  }
}

SwaggerObject _successfulRead(SwaggerObject schema) => {
  'responses': {
    '200': {'description': 'Successful response', 'schema': schema},
  },
};

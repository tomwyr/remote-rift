import 'swagger_document.dart';

// These response fields are present on successful reads even when Swagger omits them from required.
const _requiredFieldsBySchema = {
  'LolGameflowGameflowSession': ['gameData'],
  'LolGameflowGameflowGameData': ['queue'],
  'LolGameflowQueue': ['id', 'name', 'description', 'gameMode'],

  'LolGameQueuesQueue': [
    'id',
    'name',
    'description',
    'gameMode',
    'gameSelectCategory',
    'gameSelectModeGroup',

    'isEnabled',
    'isVisible',
    'isCustom',
  ],

  'LolLobbyLobbyMatchmakingSearchResource': ['searchState'],
  'LolMatchmakingMatchmakingReadyCheckResource': ['state', 'timer', 'playerResponse'],
};

// These decoded models may receive explicit nulls in optional fields.
const _schemasWithNullableOptionalFields = {
  'LolGameQueuesQueue',
  'LolGameflowGameflowGameData',
  'LolGameflowGameflowGameMap',
  'LolGameflowGameflowPhase',
  'LolGameflowGameflowSession',
  'LolGameflowQueue',

  'LolLobbyLobbyChangeGameDto',
  'LolLobbyLobbyDto',
  'LolLobbyLobbyGameConfigDto',
  'LolLobbyLobbyMatchmakingSearchResource',
  'LolLobbyLobbyMatchmakingSearchState',
  'LolLobbyLobbyParticipantDto',
  'LolLobbyLobbyPositionPreferences',

  'LolMatchmakingMatchmakingReadyCheckResource',
  'LolMatchmakingMatchmakingReadyCheckResponse',
  'LolMatchmakingMatchmakingReadyCheckState',
  'LolPerksPerkPageResource',
  'LolPerksPerkUIPerk',
  'SummonerSpell',

  'TeamBuilderDirect-ChampGridChampion',
  'TeamBuilderDirect-ChampSelectAction',
  'TeamBuilderDirect-ChampSelectMySelection',
  'TeamBuilderDirect-ChampSelectPlayerSelection',
  'TeamBuilderDirect-ChampSelectSession',
  'TeamBuilderDirect-TeambuilderDirectTypes-ChampSelectTimer',
};

void correctChampionSelectActions(SwaggerObject definitions) {
  if (definitions['TeamBuilderDirect-ChampSelectSession'] case {
    'properties': {
      'actions':
          SwaggerObject actions &&
          {
            'items': {'type': 'object', 'additionalProperties': true},
          },
    },
  }) {
    // Each turn contains an array of simultaneous actions.
    actions['items'] = {
      'type': 'array',
      'items': {r'$ref': '#/definitions/TeamBuilderDirect-ChampSelectAction'},
    };
  }
}

void correctProperties(String name, SwaggerObject definition) {
  if (!_schemasWithNullableOptionalFields.contains(name)) {
    return;
  }

  final properties = definition['properties'];
  if (properties is! SwaggerObject) {
    return;
  }

  final required = _requiredFields(name, properties, definition['required']);
  if (required.isNotEmpty) {
    definition['required'] = required;
  }

  // Preserve explicit nulls in optional fields omitted from Swagger nullability metadata.
  for (var MapEntry(key: field, value: SwaggerObject property) in properties.entries) {
    if (!required.contains(field) && !property.containsKey('x-nullable')) {
      properties[field] = {...property, 'x-nullable': true};
    }
  }
}

List<Object?> _requiredFields(String name, SwaggerObject properties, Object? upstreamRequired) {
  final additionalRequiredFields = _requiredFieldsBySchema[name] ?? const [];
  for (var field in additionalRequiredFields) {
    if (!properties.containsKey(field)) {
      throw FormatException('Missing $name.$field');
    }
  }

  final upstreamRequiredFields = switch (upstreamRequired) {
    null => const <Object?>[],
    List<Object?> fields => fields,
    _ => throw FormatException('Expected a required-fields list for $name'),
  };

  return [
    ...upstreamRequiredFields,
    for (var field in additionalRequiredFields)
      if (!upstreamRequiredFields.contains(field)) field,
  ];
}

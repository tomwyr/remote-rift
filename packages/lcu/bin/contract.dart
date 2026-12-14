/// Selects and corrects the LCU contract used by Remote Rift.
library;

import 'dart:collection';

import 'src/operation_contract.dart';
import 'src/schema_corrections.dart';
import 'src/swagger_document.dart';

/// Selects the app's operations and their referenced definitions from a Swagger 2.0 snapshot.
///
/// Applies contract corrections in place to the selected operations and definitions in [snapshot].
SwaggerObject prepareContract(SwaggerObject snapshot) {
  if (snapshot['swagger'] != '2.0') {
    throw FormatException('Expected Swagger 2.0');
  }

  if (snapshot case {'paths': SwaggerObject paths, 'definitions': SwaggerObject definitions}) {
    addMissingOperations(paths, definitions);
    correctChampionSelectActions(definitions);
    final selectedPaths = _selectPaths(paths);
    final selectedDefinitions = _selectDefinitions(selectedPaths, definitions);
    return sortSwaggerObject({
      ...snapshot,
      'paths': selectedPaths,
      'definitions': selectedDefinitions,
    });
  }
  throw FormatException('Expected Swagger paths and definitions objects');
}

SwaggerObject _selectPaths(SwaggerObject upstreamPaths) {
  final paths = <String, SwaggerObject>{};
  for (var MapEntry(key: (method, path), value: name) in appOperations.entries) {
    final route = upstreamPaths[path];
    final operation = route is SwaggerObject ? route[method] : null;
    if (route is! SwaggerObject || operation is! SwaggerObject) {
      throw FormatException('Missing ${method.toUpperCase()} $path');
    }

    operation['operationId'] = name;
    operation['tags'] = ['Lcu'];
    correctResponse(method, path, operation['responses']);

    // Path-level parameters apply to every selected operation on the route.
    final selected = paths.putIfAbsent(
      path,
      () => {
        if (route['parameters'] case List<Object?> parameters) 'parameters': parameters,
      },
    );
    selected[method] = operation;
  }

  return paths;
}

SwaggerObject _selectDefinitions(SwaggerObject paths, SwaggerObject upstreamDefinitions) {
  final definitions = <String, SwaggerObject>{};
  final pending = Queue.of(referencedDefinitionNames(paths));

  while (pending.isNotEmpty) {
    final name = pending.removeFirst();
    if (definitions.containsKey(name)) {
      continue;
    }

    final definition = upstreamDefinitions[name];
    if (definition is! SwaggerObject) {
      throw FormatException('Missing schema $name');
    }

    correctProperties(name, definition);

    // Record each schema before following its references so cycles terminate.
    definitions[name] = definition;
    pending.addAll(referencedDefinitionNames(definition));
  }
  return definitions;
}

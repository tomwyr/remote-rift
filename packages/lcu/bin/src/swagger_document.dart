import 'dart:collection';

typedef SwaggerObject = Map<String, dynamic>;

const _definitionPrefix = '#/definitions/';

/// Sorts object keys recursively for reproducible generation while preserving array order.
SwaggerObject sortSwaggerObject(SwaggerObject object) {
  return SplayTreeMap.of(object.map((key, value) => MapEntry(key, _sortValue(value))));
}

Iterable<String> referencedDefinitionNames(Object? value) sync* {
  switch (value) {
    case List<Object?> items:
      for (var item in items) {
        yield* referencedDefinitionNames(item);
      }

    case SwaggerObject object:
      if (object[r'$ref'] case String reference when reference.startsWith(_definitionPrefix)) {
        yield reference.substring(_definitionPrefix.length);
      }
      for (var child in object.values) {
        yield* referencedDefinitionNames(child);
      }
  }
}

Object? _sortValue(Object? value) {
  return switch (value) {
    SwaggerObject object => sortSwaggerObject(object),
    List<Object?> items => items.map(_sortValue).toList(),
    _ => value,
  };
}

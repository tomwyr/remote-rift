import 'dart:convert';
import 'dart:io';

import 'package:swagger_parser/swagger_parser.dart';

import 'operation_contract.dart';
import 'swagger_document.dart';

Future<GenerationResult> generateClient(SwaggerObject contract) async {
  const config = GenerationConfig(
    httpClient: .http,
    apiMetadata: .generate,
    generateDocs: false,
    pageWidth: 100,
  );

  try {
    final result = await const SwaggerParserRunner().generate(
      .json(jsonEncode(contract)),
      config: config,
    );
    result.diagnostics.forEach(_report);
    return result;
  } on GenerationException catch (error) {
    error.diagnostics.forEach(_report);
    rethrow;
  }
}

/// Checks that every selected operation is present in the generated client metadata.
void checkOperationCoverage(GenerationResult result) {
  final expected = {
    for (var MapEntry(key: (method, path), value: name) in appOperations.entries)
      (name, method.toUpperCase(), path),
  };
  final generated = _readGeneratedOperations(result);

  final missing = [
    for (var (name, method, path) in expected)
      if (!generated.contains((name, method, path))) '$method $path',
  ];
  if (missing.isNotEmpty) {
    throw StateError('Generator omitted operations: ${missing.join(', ')}');
  }
}

void _report(Diagnostic diagnostic) {
  stderr.writeln('${diagnostic.code}: ${diagnostic.message} ${diagnostic.documentPath ?? ''}');
}

Set<(String, String, String)> _readGeneratedOperations(GenerationResult result) {
  final pattern = RegExp(
    r'operationId:\s*"([^"]+)",\s*method:\s*"([^"]+)",\s*path:\s*"([^"]+)"',
  );
  final metadataFiles = result.files.where(
    (file) => file.relativePath.endsWith('_client_metadata.dart'),
  );

  return {
    for (var file in metadataFiles)
      for (var match in pattern.allMatches(file.content))
        if (match.groups([1, 2, 3]) case [String name, String method, String path])
          (name, method, path),
  };
}

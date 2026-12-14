import 'dart:convert';
import 'dart:io';

import 'package:time/time.dart';

import 'swagger_document.dart';

Future<(String, String)> resolveSnapshotSource(Uri packageRoot, List<String> arguments) async {
  if (arguments.length > 1) {
    throw FormatException('Expected at most one Swagger commit SHA');
  }

  final repositoryFile = File.fromUri(packageRoot.resolve('tool/swagger.repository'));
  final repository = (await repositoryFile.readAsString()).trim();
  if (!RegExp(r'^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$').hasMatch(repository)) {
    throw FormatException('Expected a GitHub repository in owner/name form', repository);
  }

  final argument = arguments.firstOrNull;
  final pinFile = File.fromUri(packageRoot.resolve('tool/swagger.sha'));
  final sha = argument == null || argument.isEmpty
      ? (await pinFile.readAsString()).trim()
      : argument;
  if (!RegExp(r'^[0-9a-f]{40}$').hasMatch(sha)) {
    throw FormatException('Expected a full Swagger commit SHA', sha);
  }

  return (repository, sha);
}

Future<SwaggerObject> fetchSwaggerSnapshot(String repository, String sha) async {
  final uri = Uri.https('raw.githubusercontent.com', '/$repository/$sha/lcu/swagger.json');
  final client = HttpClient()..connectionTimeout = 30.seconds;
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Swagger fetch returned HTTP ${response.statusCode}', uri: uri);
    }

    final text = await utf8.decoder.bind(response).join();
    if (jsonDecode(text) case SwaggerObject snapshot) {
      return snapshot;
    }
    throw FormatException('Expected a Swagger object from $uri');
  } finally {
    client.close(force: true);
  }
}

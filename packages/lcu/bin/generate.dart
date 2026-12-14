import 'dart:io';

import 'contract.dart';
import 'src/client_generation.dart';
import 'src/client_output.dart';
import 'src/operation_contract.dart';
import 'src/swagger_snapshot.dart';

Future<void> main(List<String> arguments) async {
  final packageRoot = Platform.script.resolve('../');
  final (repository, sha) = await resolveSnapshotSource(packageRoot, arguments);
  stdout.writeln('Generating LCU client from $repository at $sha');

  final snapshot = await fetchSwaggerSnapshot(repository, sha);
  final contract = prepareContract(snapshot);
  final result = await generateClient(contract);
  checkOperationCoverage(result);
  stdout.writeln('Generated ${appOperations.length} HTTP operations.');
  await publishClient(result, packageRoot);
}

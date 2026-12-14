import 'package:http/http.dart';
import 'package:remote_rift_lcu/remote_rift_lcu.dart' as lcu;

import 'lcu_api_client_error.dart';
import 'lcu_connection.dart';
import 'lcu_transport.dart';

class LcuApiClient({
  required LcuConnection lcuConnection,
  required Client httpClient,
}) {
  final _api = lcu.LcuClient(
    LcuTransport(lcuConnection: lcuConnection, httpClient: httpClient),
    baseUrl: .https('127.0.0.1'),
  );

  Future<T> run<T>(Future<T> Function(lcu.LcuClient api) operation) async {
    try {
      return await operation(_api);
    } on ClientException {
      // The transport translates I/O failures. The generated client uses
      // ClientException for HTTP statuses outside the operation's contract.
      throw LcuApiClientError.requestRejected;
    } catch (error) {
      if (error case FormatException() || ArgumentError() || TypeError()) {
        throw LcuApiClientError.invalidResponse;
      }
      rethrow;
    }
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart';
import 'package:time/time.dart';

import 'lcu_api_client_error.dart';
import 'lcu_connection.dart';

class LcuTransport({
  required final LcuConnection _lcuConnection,
  required final Client _httpClient,
}) extends BaseClient {
  static final _requestTimeout = 5.seconds;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    if (request is! Request) {
      throw ArgumentError.value(request, 'request', 'Expected a buffered LCU request');
    }
    final response = await _send(request);
    return StreamedResponse(
      .value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: response.request,
    );
  }

  Future<Response> _send(Request request) async {
    var refreshed = false;
    while (true) {
      try {
        final lockfile = await _lcuConnection.getLockfileData();
        final response = await _sendAttempt(request, lockfile).timeout(_requestTimeout);
        if (!response.isSuccessful) {
          throw LcuApiClientError.requestRejected;
        }
        return response;
      } catch (error) {
        // Retrying a POST could repeat an action the client already accepted.
        if (error case SocketException() when request.method != 'POST') {
          if (refreshed) {
            throw LcuApiClientError.unreachable;
          }
          // A restarted client may have changed both the port and credentials.
          await _lcuConnection.refreshLockfileData();
          refreshed = true;
          continue;
        }
        if (error case ClientException() || IOException() || TimeoutException()) {
          throw LcuApiClientError.connectionLost;
        }
        rethrow;
      }
    }
  }

  Future<Response> _sendAttempt(Request request, LcuLockfileData lockfile) async {
    final url = request.url.replace(scheme: 'https', host: '127.0.0.1', port: lockfile.port);
    final credentials = base64Encode(utf8.encode('riot:${lockfile.password}'));
    final attempt = Request(request.method, url)
      ..bodyBytes = request.bodyBytes
      ..headers.addAll({
        ...request.headers,
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/json',
      });

    final response = await _httpClient.send(attempt);
    return await .fromStream(response);
  }
}

extension on Response {
  bool get isSuccessful {
    return statusCode >= 200 && statusCode < 300;
  }
}

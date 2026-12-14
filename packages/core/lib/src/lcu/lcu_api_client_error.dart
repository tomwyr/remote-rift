enum LcuApiClientError implements Exception {
  unreachable,
  connectionLost,
  requestRejected,
  invalidResponse,
}

T requireLcuField<T>(T? value) {
  return value ?? (throw LcuApiClientError.invalidResponse);
}

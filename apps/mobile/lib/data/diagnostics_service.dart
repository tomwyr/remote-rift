import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:remote_rift_logging/remote_rift_logging.dart';

class DiagnosticsService({
  required final AppLogger _logger,
  required final FileLogStorage _logStorage,
}) {
  LogStorageStatus get storageStatus => _logStorage.storageStatus;

  Stream<LogStorageStatus> get storageStatusChanges => _logStorage.storageStatusChanges;

  void setCaptureEnabled(bool enabled) {
    _logger.setEnabled(.file, enabled);
  }

  Future<void> clearLogs() async {
    try {
      await _logStorage.clear();
    } catch (_) {
      throw DiagnosticsServiceError.clearFailed;
    }
  }

  /// Prepares a temporary snapshot for sharing, or returns null if there are no retained logs.
  ///
  /// The caller uses [discardShare] after sharing finishes or is abandoned.
  Future<File?> prepareShare() async {
    try {
      final directory = await getTemporaryDirectory();
      return await _logStorage.snapshot(directory);
    } catch (_) {
      throw DiagnosticsServiceError.preparationFailed;
    }
  }

  Future<void> discardShare(File snapshot) async {
    try {
      if (await snapshot.exists()) {
        await snapshot.delete();
      }
      await snapshot.parent.delete();
    } catch (_) {
      throw DiagnosticsServiceError.discardFailed;
    }
  }
}

enum DiagnosticsServiceError implements Exception {
  clearFailed,
  preparationFailed,
  discardFailed,
}

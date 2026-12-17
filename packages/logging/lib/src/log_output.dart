import 'dart:convert';
import 'dart:io';

import 'file_log_storage.dart';
import 'log_config.dart';
import 'log_record.dart';
import 'log_storage.dart';
import 'log_storage_queue.dart';

/// Receives diagnostic records after initialization.
abstract interface class LogOutput {
  Future<void> initialize();

  Future<void> log(LogRecord record);
}

class ConsoleLogOutput implements LogOutput {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> log(LogRecord record) async {
    print(jsonEncode(record.toJson()));
  }
}

/// Writes diagnostic records as NDJSON and serializes access to the retained file.
class FileLogOutput(Directory directory, String exportFilename, {LogConfig? config})
    implements LogOutput, FileLogStorage {
  final _storage = LogStorage(directory, exportFilename, config ?? LogConfig());
  late final _queue = LogStorageQueue(_storage.invalidate);

  @override
  LogStorageStatus get storageStatus => _queue.status;

  @override
  Stream<LogStorageStatus> get storageStatusChanges => _queue.statusChanges;

  @override
  Future<void> initialize() async {
    try {
      await _queue.run(_storage.prune);
    } on LogStorageError {
      // Keep startup and console diagnostics available when file storage fails.
    }
  }

  @override
  Future<void> log(LogRecord record) async {
    final bytes = record.encodeLine();
    try {
      await _queue.run(() => _storage.append(record.timestamp, bytes));
    } on LogStorageError {
      // Let the app operation continue and surface the write failure through storage status.
    }
  }

  @override
  Future<File?> snapshot(Directory temporaryDirectory) async {
    return await _queue.run(() => _storage.snapshot(temporaryDirectory));
  }

  @override
  Future<void> clear() async {
    await _queue.run(_storage.clear);
  }
}

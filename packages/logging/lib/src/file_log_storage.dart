import 'dart:io';

import 'log_storage_queue.dart';

/// Reports file storage status and manages retained records independently of capture.
abstract interface class FileLogStorage {
  /// Provides empty storage without accessing the file system.
  factory empty() = _EmptyLogStorage;

  /// The result of the most recent file storage operation.
  LogStorageStatus get storageStatus;

  /// Emits subsequent changes to [storageStatus].
  Stream<LogStorageStatus> get storageStatusChanges;

  /// Copies retained logs into a new subdirectory of [temporaryDirectory].
  ///
  /// Returns null if there are no retained logs. The caller deletes the snapshot and its
  /// subdirectory after use.
  Future<File?> snapshot(Directory temporaryDirectory);

  /// Removes retained records.
  Future<void> clear();
}

final class _EmptyLogStorage implements FileLogStorage {
  @override
  LogStorageStatus get storageStatus => .ready;

  @override
  Stream<LogStorageStatus> get storageStatusChanges => .empty();

  @override
  Future<File?> snapshot(Directory temporaryDirectory) async => null;

  @override
  Future<void> clear() async {}
}

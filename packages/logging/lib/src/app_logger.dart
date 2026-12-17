import 'dart:io';

import 'package:clock/clock.dart';

import 'file_log_storage.dart';
import 'log_config.dart';
import 'log_output.dart';
import 'log_record.dart';

/// Routes diagnostic records to the enabled targets.
class AppLogger._(
  final Map<LogTarget, LogOutput> _targets,

  /// The file target's storage handle for status, snapshots, and clearing.
  final FileLogStorage logStorage,
  final String _app,
  final String _appVersion,
  final String _sessionId,
) {
  final _enabledTargets = <LogTarget>{};

  /// Creates a logger with no output targets or retained records.
  factory mute() => AppLogger._(const {}, .empty(), '', '', '');

  /// Opens a logger with file and console output disabled.
  ///
  /// Supply the basename for exported logs as [exportFilename].
  ///
  /// Opening the logger prunes retained file logs according to [config]. Open only one logger
  /// per [storageDirectory] so writes, snapshots, and clearing share a queue.
  static Future<AppLogger> open({
    required Directory storageDirectory,
    required String exportFilename,
    required String app,
    required String appVersion,
    required String sessionId,
    LogConfig? config,
  }) async {
    final file = FileLogOutput(storageDirectory, exportFilename, config: config);
    final targets = {
      LogTarget.file: file,
      LogTarget.console: ConsoleLogOutput(),
    };
    await [for (final target in targets.values) target.initialize()].wait;
    return AppLogger._(targets, file, app, appVersion, sessionId);
  }

  /// Controls whether [target] receives new records.
  void setEnabled(LogTarget target, bool enabled) {
    if (enabled) {
      _enabledTargets.add(target);
    } else {
      _enabledTargets.remove(target);
    }
  }

  /// Sends one event record to each enabled target.
  ///
  /// Supply a stable [event] name and allowlisted JSON [details] for both file and console output.
  Future<void> record(
    String event,
    LogSeverity severity, {
    Map<String, Object?>? details,
  }) async {
    if (_enabledTargets.isEmpty) return;

    final targets = [
      for (final target in _targets.entries)
        if (_enabledTargets.contains(target.key)) target.value,
    ];
    if (targets.isEmpty) return;

    final record = LogRecord(
      schemaVersion: 1,
      timestamp: clock.now().toUtc(),
      app: _app,
      appVersion: _appVersion,
      sessionId: _sessionId,
      severity: severity,
      event: event,
      details: details,
    );
    await [for (final target in targets) target.log(record)].wait;
  }
}

enum LogTarget { file, console }

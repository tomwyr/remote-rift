import 'dart:io';

import 'package:clock/clock.dart';
import 'package:path/path.dart' as path;
import 'package:remote_rift_core/remote_rift_core.dart';

import 'champion_history.dart';

class ChampionHistoryStore(Directory directory) {
  final _store = JsonFileStore<ChampionHistory>(
    path: path.join(directory.path, 'champion-history.json'),
    fromJson: ChampionHistory.fromJson,
    toJson: (history) => history.toJson(),
  );

  Future<ChampionHistory> load() async {
    try {
      final history = await _store.load();
      if (history == null) return .empty();

      final recent = history.pruned(clock.now());
      if (recent == history) return history;

      return await _store.update((current) => (current ?? history).pruned(clock.now()));
    } catch (error) {
      if (error case FileSystemException() || FormatException() || TypeError()) {
        throw ChampionHistoryError.unavailable;
      }
      rethrow;
    }
  }

  Future<ChampionHistory> record(
    ChampionAction action,
    int championId,
  ) async {
    try {
      return await _store.update((history) {
        final current = history ?? ChampionHistory.empty();
        return current.recording(action, championId);
      });
    } catch (error) {
      if (error case FileSystemException() || FormatException() || TypeError()) {
        throw ChampionHistoryError.unavailable;
      }
      rethrow;
    }
  }
}

enum ChampionHistoryError implements Exception { unavailable }

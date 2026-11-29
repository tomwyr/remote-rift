import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../data/api_client.dart';
import '../../data/champion_history.dart';
import '../../data/champion_history_store.dart';
import '../../data/champion_select_catalog.dart';
import '../../data/models.dart';
import 'champion_select_state.dart';

class ChampionSelectCubit({
  required final RemoteRiftApiClient _apiClient,
  required final ChampionHistoryStore _historyStore,
  required ChampionSelect championSelect,
}) extends Cubit<ChampionSelectState> {
  this : super(Initial(championSelect: championSelect));

  final _events = StreamController<ChampionSelectEvent>.broadcast();
  var _history = ChampionHistory.empty();
  var _nextHistoryRevision = 0;
  var _historyRevision = 0;

  Stream<ChampionSelectEvent> get events => _events.stream;

  void initialize() async {
    await [loadCatalog(), _loadHistory()].wait;
  }

  Future<void> loadCatalog() async {
    emit(Loading(championSelect: state.championSelect));
    try {
      final catalog = await _apiClient.getChampSelectCatalog();
      if (isClosed) return;
      emit(
        Data(
          championSelect: state.championSelect,
          catalog: catalog.sorted(),
          history: _history,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(Failed(championSelect: state.championSelect));
    }
  }

  void updateChampionSelect(ChampionSelect championSelect) {
    emit(switch (state) {
      Initial() => Initial(championSelect: championSelect),
      Loading() => Loading(championSelect: championSelect),
      Failed() => Failed(championSelect: championSelect),
      Data data => data.copyWith(championSelect: championSelect),
    });
  }

  Future<void> pickChampion({required int championId}) async {
    final result = await _runAction(.pickChampion, () async {
      await _apiClient.pickChampion(championId: championId);
    });
    if (result == .succeeded) {
      await _recordHistory(.pick, championId);
    }
  }

  Future<void> banChampion({required int championId}) async {
    final result = await _runAction(.banChampion, () async {
      await _apiClient.banChampion(championId: championId);
    });
    if (result == .succeeded) {
      await _recordHistory(.ban, championId);
    }
  }

  Future<void> banNoChampion() async {
    await _runAction(.banChampion, _apiClient.banNoChampion);
  }

  Future<void> changeSummonerSpell({
    required int spellId,
    required ChampionSelectSummonerSpellSlot slot,
  }) async {
    final ChampionSelectAction action = switch (slot) {
      .first => .firstSpell,
      .second => .secondSpell,
    };
    await _runAction(action, () async {
      await _apiClient.changeSummonerSpell(spellId: spellId, slot: slot);
    });
  }

  Future<void> lockIn() async {
    await _runAction(
      .lockIn,
      _apiClient.lockInChampion,
      completedEvent: .lockedIn,
    );
  }

  Future<_ChampionSelectActionResult> _runAction(
    ChampionSelectAction action,
    AsyncCallback operation, {
    ChampionSelectEvent completedEvent = .actionCompleted,
  }) async {
    if (!_beginAction(action)) {
      return .skipped;
    }
    try {
      await operation();
      if (isClosed) return .succeeded;
      _finishAction(action);
      _events.add(completedEvent);
      return .succeeded;
    } catch (_) {
      if (isClosed) return .failed;
      _finishAction(action, failed: true);
      return .failed;
    }
  }

  bool _beginAction(ChampionSelectAction action) {
    final currentData = switch (state) {
      final Data data => data,
      _ => null,
    };

    if (currentData == null || currentData.statusOf(action) == .submitting) {
      return false;
    }

    final actionStatuses = {...currentData.actionStatuses};
    actionStatuses[action] = .submitting;
    emit(currentData.copyWith(actionStatuses: actionStatuses));
    return true;
  }

  void _finishAction(ChampionSelectAction action, {bool failed = false}) {
    final currentData = switch (state) {
      final Data data => data,
      _ => null,
    };

    if (currentData == null) {
      return;
    }

    final actionStatuses = {...currentData.actionStatuses};
    if (failed) {
      actionStatuses[action] = .failed;
    } else {
      actionStatuses.remove(action);
    }
    emit(currentData.copyWith(actionStatuses: actionStatuses));
  }

  @override
  Future<void> close() async {
    await [_events.close(), super.close()].wait;
  }

  Future<void> _loadHistory() async {
    final revision = _historyRevision;
    try {
      final history = await _historyStore.load();
      _publishHistory(history, revision);
    } on ChampionHistoryError {
      // The catalog can render with the default empty history.
    }
  }

  Future<void> _recordHistory(ChampionSelectChampionAction action, int championId) async {
    final revision = ++_nextHistoryRevision;
    try {
      final history = await _historyStore.record(action, championId);
      _publishHistory(history, revision);
    } on ChampionHistoryError {
      // Keep the last published history when the write fails.
    }
  }

  void _publishHistory(ChampionHistory history, int revision) {
    if (isClosed || revision < _historyRevision) {
      return;
    }
    _historyRevision = revision;
    _history = history;
    if (state case Data data) {
      emit(data.copyWith(history: history));
    }
  }
}

enum _ChampionSelectActionResult { skipped, failed, succeeded }

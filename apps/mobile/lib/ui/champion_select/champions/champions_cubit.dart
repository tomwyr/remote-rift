import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/api_client.dart';
import '../../../data/champion_history.dart';
import '../../../data/champion_history_store.dart';
import '../../../data/champion_select_catalog.dart';
import '../../common/action_status.dart';
import 'champions_state.dart';

class ChampionsCubit({
  required final RemoteRiftApiClient _apiClient,
  required final ChampionHistoryStore _historyStore,
}) extends Cubit<ChampionsState> {
  this : super(Initial());

  var _history = ChampionHistory.empty();
  var _nextHistoryRevision = 0;
  var _historyRevision = 0;

  final _events = StreamController<ChampionAction>.broadcast();
  Stream<ChampionAction> get events => _events.stream;

  void initialize() async {
    await [_loadCatalog(), _loadHistory()].wait;
  }

  void retry() async {
    await _loadCatalog();
  }

  void pickChampion({required int championId}) async {
    await _runAction(.pick, () async {
      await _apiClient.pickChampion(championId: championId);
    }, championId: championId);
  }

  void banChampion({required int championId}) async {
    await _runAction(.ban, () async {
      await _apiClient.banChampion(championId: championId);
    }, championId: championId);
  }

  void banNoChampion() async {
    await _runAction(.ban, _apiClient.banNoChampion);
  }

  Future<void> _loadCatalog() async {
    if (isClosed || state is Loading || state is Data) return;

    emit(Loading());
    try {
      final catalog = await _apiClient.getChampSelectCatalog();
      if (isClosed) return;
      final champions = ChampionCatalog.sorted(champions: catalog.champions, history: _history);
      final actions = ChampionsActions.initial();
      emit(Data(catalog: champions, actions: actions));
    } catch (_) {
      if (isClosed) return;
      emit(Failed());
    }
  }

  Future<void> _runAction(
    ChampionAction action,
    AsyncCallback operation, {
    int? championId,
  }) async {
    final current = state;
    if (current is! Data || current.actions.statusOf(action) == .submitting) {
      return;
    }

    _setActionStatus(action, .submitting);
    try {
      await operation();
    } catch (_) {
      if (!isClosed) {
        _setActionStatus(action, .failed);
      }
      return;
    }

    if (!isClosed) {
      _setActionStatus(action, .idle);
      _events.add(action);
    }

    if (championId != null) {
      await _recordHistory(action, championId);
    }
  }

  void _setActionStatus(ChampionAction action, ActionStatus status) {
    if (state case Data current) {
      final actions = switch (action) {
        .pick => current.actions.copyWith(pickChampion: status),
        .ban => current.actions.copyWith(banChampion: status),
      };
      emit(current.copyWith(actions: actions));
    }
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

  Future<void> _recordHistory(ChampionAction action, int championId) async {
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

    if (state case Data current) {
      final catalog = ChampionCatalog.sorted(
        champions: current.catalog.champions,
        history: history,
      );
      emit(current.copyWith(catalog: catalog));
    }
  }

  @override
  Future<void> close() async {
    await [_events.close(), super.close()].wait;
  }
}

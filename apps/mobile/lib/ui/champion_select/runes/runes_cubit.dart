import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/api_client.dart';
import 'runes_state.dart';

class RunesCubit({
  required final RemoteRiftApiClient _apiClient,
  required RuneSessionSnapshot session,
}) extends Cubit<RunesState> {
  this : super(.initial(session));

  var _catalogRevision = 0;

  final _events = StreamController<RunesEvent>.broadcast();
  Stream<RunesEvent> get events => _events.stream;

  void updateSession(RuneSessionSnapshot session) async {
    final previous = state;
    if (isClosed || previous.session == session) {
      return;
    }

    final next = previous.copyWith(session: session);
    if (next.needsCatalogReload(previous)) {
      await _loadCatalog(next);
      return;
    }

    emit(next);
  }

  void loadCatalog() async {
    if (isClosed || state.catalog is Loading) {
      return;
    }
    await _loadCatalog(state);
  }

  void clearCatalog() {
    if (isClosed) return;

    _replaceCatalog(state, Initial());
  }

  void selectRuneSet(RuneSetSelection selection) async {
    final current = state;
    if (isClosed || !current.canSelect) return;

    final revision = _catalogRevision;
    final submitting = current.copyWith(selectRuneSetStatus: .submitting);
    emit(submitting);

    try {
      await _apiClient.selectRuneSet(selection);
    } catch (_) {
      if (isClosed) return;

      final next = state.copyWith(
        selectRuneSetStatus: revision == _catalogRevision ? .failed : .idle,
      );
      emit(next);
      return;
    }

    if (isClosed) return;

    final next = state.copyWith(selectRuneSetStatus: .idle);
    emit(next);
    if (revision == _catalogRevision) {
      _events.add(.selectionCompleted);
    }
  }

  Future<void> _loadCatalog(RunesState sourceState) async {
    _replaceCatalog(sourceState, Loading());
    final revision = _catalogRevision;

    final RuneSetCatalog catalog;
    try {
      catalog = await _apiClient.getRuneSets();
    } catch (_) {
      if (isClosed || revision != _catalogRevision) return;

      final failed = state.copyWith(catalog: Failed());
      emit(failed);
      return;
    }

    if (isClosed || revision != _catalogRevision) return;

    final loaded = state.copyWith(catalog: Data(catalog: catalog));
    emit(loaded);
  }

  void _replaceCatalog(RunesState sourceState, RuneCatalog catalog) {
    ++_catalogRevision;
    final submitting = sourceState.selectRuneSetStatus == .submitting;
    final updated = sourceState.copyWith(
      catalog: catalog,
      selectRuneSetStatus: submitting ? .submitting : .idle,
    );
    emit(updated);
  }

  @override
  Future<void> close() async {
    await [_events.close(), super.close()].wait;
  }
}

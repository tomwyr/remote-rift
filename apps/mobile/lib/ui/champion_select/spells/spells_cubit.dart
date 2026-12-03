import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../../data/api_client.dart';
import '../../../data/champion_select_catalog.dart';
import '../../common/action_status.dart';
import 'spells_state.dart';

class SpellsCubit({
  required final RemoteRiftApiClient _apiClient,
}) extends Cubit<SpellsState> {
  this : super(Initial());

  final _events = StreamController<ChampionSelectSummonerSpellSlot>.broadcast();
  Stream<ChampionSelectSummonerSpellSlot> get events => _events.stream;

  void initialize() async {
    await _loadCatalog();
  }

  void retry() async {
    await _loadCatalog();
  }

  void changeSummonerSpell({
    required int spellId,
    required ChampionSelectSummonerSpellSlot slot,
  }) async {
    final current = state;
    if (current is! Data || current.actions.statusOf(slot) == .submitting) {
      return;
    }

    _setActionStatus(slot, .submitting);
    try {
      await _apiClient.changeSummonerSpell(spellId: spellId, slot: slot);
      if (isClosed) return;
      _setActionStatus(slot, .idle);
      _events.add(slot);
    } catch (_) {
      if (isClosed) return;
      _setActionStatus(slot, .failed);
    }
  }

  Future<void> _loadCatalog() async {
    if (isClosed || state is Loading || state is Data) return;

    emit(Loading());
    try {
      final catalog = await _apiClient.getChampSelectCatalog();
      if (isClosed) return;
      final spells = SummonerSpellCatalog.sorted(spells: catalog.summonerSpells);
      final actions = SpellsActions.initial();
      emit(Data(catalog: spells, actions: actions));
    } catch (_) {
      if (isClosed) return;
      emit(Failed());
    }
  }

  void _setActionStatus(ChampionSelectSummonerSpellSlot slot, ActionStatus status) {
    if (state case Data current) {
      final actions = switch (slot) {
        .first => current.actions.copyWith(firstSpell: status),
        .second => current.actions.copyWith(secondSpell: status),
      };
      emit(current.copyWith(actions: actions));
    }
  }

  @override
  Future<void> close() async {
    await [_events.close(), super.close()].wait;
  }
}

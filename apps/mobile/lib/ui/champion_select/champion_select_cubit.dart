import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';

import '../../data/api_client.dart';
import 'champion_select_state.dart';

class ChampionSelectCubit({
  required final RemoteRiftApiClient _apiClient,
  required ChampionSelect championSelect,
}) extends Cubit<ChampionSelectState> {
  this : super(.initial(championSelect));

  void updateChampionSelect(ChampionSelect championSelect) {
    emit(state.copyWith(championSelect: championSelect));
  }

  void lockIn() async {
    if (!state.allowsAction(.lockInChampion) || state.lockInStatus == .submitting) return;

    emit(state.copyWith(lockInStatus: .submitting));
    try {
      await _apiClient.lockInChampion();
      if (isClosed) return;
      emit(state.copyWith(lockInStatus: .idle));
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(lockInStatus: .failed));
    }
  }
}

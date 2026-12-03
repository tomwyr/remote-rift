import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../i18n/strings.g.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/picker/picker_sheet.dart';
import '../champion_select_cubit.dart';
import '../picker_entries_factory.dart';
import '../widgets/catalog_failure.dart';
import 'champions_cubit.dart';
import 'champions_state.dart';

class const ChampionsSheet({
  super.key,
  required final ChampionAction action,
}) extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required ChampionAction action,
  }) async {
    final championSelectCubit = context.read<ChampionSelectCubit>();
    final championsCubit = context.read<ChampionsCubit>();

    await AppBottomSheet.show<void>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: championSelectCubit),
          BlocProvider.value(value: championsCubit),
        ],
        child: ChampionsSheet(action: action),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChampionsCubit>();
    final phase = context.select(
      (ChampionSelectCubit cubit) => cubit.state.championSelect.phase,
    );

    final title = switch (action) {
      .pick when phase == .planning => t.championSelect.preferredTitle,
      .pick => t.championSelect.pickTitle,
      .ban => t.championSelect.banTitle,
    };
    final description = switch (action) {
      .pick when phase == .planning => t.championSelect.preferredGuidance,
      .pick => t.championSelect.pickGuidance,
      .ban => t.championSelect.banGuidance,
    };

    return AppBottomSheet(
      title: title,
      description: description,
      child: EventsListener(
        events: cubit.events,
        onEvent: _onEvent,
        child: _Content(action: action),
      ),
    );
  }

  void _onEvent(BuildContext context, ChampionAction completedAction) {
    if (completedAction == action) {
      Navigator.of(context).pop();
    }
  }
}

class const _Content({
  required final ChampionAction action,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ChampionsCubit>();
    final state = cubit.state;

    return switch (state) {
      Initial() || Loading() => const Center(child: CircularProgressIndicator()),
      Failed() => ChampionSelectCatalogFailure(onRetry: cubit.retry),
      Data data => _ChampionPicker(data: data, action: action),
    };
  }
}

class const _ChampionPicker({
  required final Data data,
  required final ChampionAction action,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChampionsCubit>();
    final (unavailableChampionIds, selectedName) = context.select(
      (ChampionSelectCubit cubit) {
        final championSelect = cubit.state.championSelect;
        final selectedName = action == .pick ? championSelect.champion?.name : null;
        return (championSelect.unavailableChampionIds, selectedName);
      },
    );

    final actionStatus = data.actions.statusOf(action);
    final submitting = actionStatus == .submitting;
    final failureMessage = actionStatus == .failed ? t.championSelect.actionFailed : null;

    return Expanded(
      child: PickerSheet<int?>(
        entriesBuilder: (query) => ChampionSelectPickerEntries.champions(
          data.catalog,
          action: action,
          query: query,
          unavailableIds: unavailableChampionIds,
          selectedName: selectedName,
        ),
        onSelected: (championId) => _select(cubit, championId),
        submitting: submitting,
        failureMessage: failureMessage,
      ),
    );
  }

  void _select(ChampionsCubit cubit, int? championId) {
    switch (action) {
      case .pick when championId != null:
        cubit.pickChampion(championId: championId);
      case .ban when championId != null:
        cubit.banChampion(championId: championId);
      case .ban:
        cubit.banNoChampion();
      case .pick:
        return;
    }
  }
}

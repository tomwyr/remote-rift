import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../i18n/strings.g.dart';
import '../../common/navigation.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/picker/picker_sheet.dart';
import '../picker_entries_factory.dart';
import '../widgets/catalog_failure.dart';
import 'runes_cubit.dart';
import 'runes_state.dart';

class const RunesSheet({super.key}) extends StatelessWidget {
  static Future<void> show(BuildContext context) async {
    final cubit = context.read<RunesCubit>();

    await AppBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const RunesSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RunesCubit>();
    final catalog = context.select((RunesCubit cubit) => cubit.state.catalog);

    return AppBottomSheet(
      title: t.runes.pickerTitle,
      description: t.runes.pickerGuidance,
      child: Lifecycle(
        onInit: cubit.loadCatalog,
        onDispose: cubit.clearCatalog,
        child: EventsListener(
          events: cubit.events,
          onEvent: _onEvent,
          child: switch (catalog) {
            Initial() || Loading() => const Center(child: CircularProgressIndicator()),
            Failed() => ChampionSelectCatalogFailure(onRetry: cubit.loadCatalog),
            Data data => _RunePicker(data: data),
          },
        ),
      ),
    );
  }

  void _onEvent(BuildContext context, RunesEvent event) {
    switch (event) {
      case .selectionCompleted:
        context.popIfCurrent();
    }
  }
}

class const _RunePicker({required final Data data}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RunesCubit>();
    final (runeSet, actionStatus) = context.select((RunesCubit cubit) {
      final state = cubit.state;
      return (state.session.runeSet, state.selectRuneSetStatus);
    });
    final submitting = actionStatus == .submitting;
    final failureMessage = actionStatus == .failed ? t.championSelect.actionFailed : null;

    return Expanded(
      child: PickerSheet<RuneSetSelection>(
        entriesBuilder: (_) => ChampionSelectPickerEntries.runes(
          data.catalog,
          runeSet: runeSet,
        ),
        onSelected: cubit.selectRuneSet,
        showSearch: false,
        submitting: submitting,
        failureMessage: failureMessage,
      ),
    );
  }
}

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
import 'spells_cubit.dart';
import 'spells_state.dart';

class const SpellsSheet({
  super.key,
  required final ChampionSelectSummonerSpellSlot slot,
}) extends StatelessWidget {
  static Future<void> show(
    BuildContext context, {
    required ChampionSelectSummonerSpellSlot slot,
  }) async {
    final championSelectCubit = context.read<ChampionSelectCubit>();
    final spellsCubit = context.read<SpellsCubit>();

    await AppBottomSheet.show<void>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: championSelectCubit),
          BlocProvider.value(value: spellsCubit),
        ],
        child: SpellsSheet(slot: slot),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SpellsCubit>();

    final title = switch (slot) {
      .first => t.championSelect.spell1Title,
      .second => t.championSelect.spell2Title,
    };
    final description = t.championSelect.spellGuidance;

    return AppBottomSheet(
      title: title,
      description: description,
      child: EventsListener(
        events: cubit.events,
        onEvent: _onEvent,
        child: _Content(slot: slot),
      ),
    );
  }

  void _onEvent(BuildContext context, ChampionSelectSummonerSpellSlot completedSlot) {
    if (completedSlot == slot) {
      Navigator.of(context).pop();
    }
  }
}

class const _Content({
  required final ChampionSelectSummonerSpellSlot slot,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SpellsCubit>();
    final state = cubit.state;

    return switch (state) {
      Initial() || Loading() => const Center(child: CircularProgressIndicator()),
      Failed() => ChampionSelectCatalogFailure(onRetry: cubit.retry),
      Data data => _SpellPicker(data: data, slot: slot),
    };
  }
}

class const _SpellPicker({
  required final Data data,
  required final ChampionSelectSummonerSpellSlot slot,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SpellsCubit>();
    final selectedName = context.select((ChampionSelectCubit cubit) {
      final championSelect = cubit.state.championSelect;
      return switch (slot) {
        .first => championSelect.spell1?.name,
        .second => championSelect.spell2?.name,
      };
    });

    final actionStatus = data.actions.statusOf(slot);
    final submitting = actionStatus == .submitting;
    final failureMessage = actionStatus == .failed ? t.championSelect.actionFailed : null;

    return Expanded(
      child: PickerSheet<int>(
        entriesBuilder: (query) => ChampionSelectPickerEntries.spells(
          data.catalog,
          query: query,
          selectedName: selectedName,
        ),
        onSelected: (spellId) => cubit.changeSummonerSpell(spellId: spellId, slot: slot),
        submitting: submitting,
        failureMessage: failureMessage,
      ),
    );
  }
}

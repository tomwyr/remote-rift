import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../dependencies.dart';
import '../../../i18n/strings.g.dart';
import '../../widgets/layout.dart';
import '../champion_select_cubit.dart';
import 'spells_cubit.dart';
import 'spells_sheet.dart';

class const SpellsCard({super.key}) extends StatelessWidget {
  static Widget builder() {
    return BlocProvider(
      create: Dependencies.spellsCubit,
      child: const SpellsCard(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SpellsCubit>();

    return Lifecycle(
      onInit: cubit.initialize,
      child: AppStatusSection(
        label: t.championSelect.spellsLabel,
        titlePlaceholder: const Column(
          children: [
            _SpellRow(slot: .first),
            Divider(),
            _SpellRow(slot: .second),
          ],
        ),
      ),
    );
  }
}

class const _SpellRow({
  required final ChampionSelectSummonerSpellSlot slot,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (name, enabled) = context.select((ChampionSelectCubit cubit) {
      final championSelect = cubit.state.championSelect;
      final name = switch (slot) {
        .first => championSelect.spell1?.name,
        .second => championSelect.spell2?.name,
      };
      final enabled = championSelect.actionAvailability.changeSummonerSpells;

      return (name, enabled);
    });

    return ListTile(
      contentPadding: .zero,
      onTap: enabled ? () => SpellsSheet.show(context, slot: slot) : null,
      title: Text(switch (slot) {
        .first => t.championSelect.spell1Label,
        .second => t.championSelect.spell2Label,
      }),
      trailing: Row(
        mainAxisSize: .min,
        children: [
          Text(name ?? t.championSelect.unavailable),
          if (enabled) const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

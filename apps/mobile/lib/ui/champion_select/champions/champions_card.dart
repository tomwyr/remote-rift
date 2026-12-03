import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../dependencies.dart';
import '../../../i18n/strings.g.dart';
import '../../widgets/layout.dart';
import '../champion_select_cubit.dart';
import 'champions_cubit.dart';
import 'champions_sheet.dart';

class const ChampionsCard({super.key}) extends StatelessWidget {
  static Widget builder() {
    return BlocProvider(
      create: Dependencies.championsCubit,
      child: const ChampionsCard(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChampionsCubit>();
    final (pickAvailable, banAvailable) = context.select((ChampionSelectCubit cubit) {
      final availability = cubit.state.championSelect.actionAvailability;
      return (availability.pickChampion, availability.banChampion);
    });

    return Lifecycle(
      onInit: cubit.initialize,
      child: switch ((pickAvailable, banAvailable)) {
        (true, _) => const _PickChampionButton(),
        (_, true) => const _BanChampionButton(),
        _ => const _ChampionStatus(),
      },
    );
  }
}

class const _PickChampionButton() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final planning = context.select(
      (ChampionSelectCubit cubit) => cubit.state.championSelect.phase == .planning,
    );

    return InkWell(
      onTap: () => ChampionsSheet.show(context, action: .pick),
      borderRadius: const .all(.circular(16)),
      child: _ChampionSection(
        label: planning ? t.championSelect.preferredAction : t.championSelect.pickAction,
        description: planning ? t.championSelect.preferredGuidance : t.championSelect.pickGuidance,
      ),
    );
  }
}

class const _BanChampionButton() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => ChampionsSheet.show(context, action: .ban),
      borderRadius: const .all(.circular(16)),
      child: _ChampionSection(
        label: t.championSelect.banAction,
        description: t.championSelect.banGuidance,
      ),
    );
  }
}

class const _ChampionStatus() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final action = context.select(
      (ChampionSelectCubit cubit) => cubit.state.championSelect.championAction,
    );
    final label = switch (action) {
      .pick => t.championSelect.pickAction,
      .ban => t.championSelect.banAction,
      null => t.championSelect.championLabel,
    };

    return _ChampionSection(label: label);
  }
}

class const _ChampionSection({
  required final String label,
  final String? description,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ChampionSelectCubit>();
    final state = cubit.state;
    final title = state.championSelect.champion?.name ?? t.championSelect.noChampion;
    final lockInAction = state.canLockIn
        ? AppStatusAction(
            label: t.championSelect.lockInAction,
            onPressed: state.lockInStatus == .submitting ? null : cubit.lockIn,
          )
        : null;

    return AppStatusSection(
      label: label,
      title: title,
      description: description,
      action: lockInAction,
    );
  }
}

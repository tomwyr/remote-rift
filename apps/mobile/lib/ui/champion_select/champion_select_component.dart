import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

import '../../data/models.dart';
import '../../dependencies.dart';
import '../../i18n/strings.g.dart';
import '../common/countdown_haptics.dart';
import '../common/duration.dart';
import '../common/utils.dart';
import '../game/widgets/game_data_body.dart';
import '../widgets/bloc_listener.dart';
import '../widgets/layout.dart';
import '../widgets/time_countdown.dart';
import 'champion_select_cubit.dart';
import 'champion_select_state.dart';
import 'champions/champions_card.dart';
import 'runes/runes_card.dart';
import 'runes/runes_scope.dart';
import 'spells/spells_card.dart';
import 'swaps/swaps_card.dart';
import 'swaps/swaps_cubit.dart';
import 'swaps/swaps_scope.dart';

class const ChampionSelectComponent({
  super.key,
  required final String? queueName,
}) extends StatelessWidget {
  static Widget builder({
    required String? queueName,
    required ChampionSelect championSelect,
  }) {
    return BlocProvider(
      create: (context) => Dependencies.championSelectCubit(
        context,
        championSelect: championSelect,
      ),
      child: Builder(
        builder: (context) {
          context.read<ChampionSelectCubit>().updateChampionSelect(championSelect);
          return RunesScope(
            child: SwapsScope(child: ChampionSelectComponent(queueName: queueName)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ChampionSelectCubit>();

    return BlocTransitionListener(
      bloc: cubit,
      listener: _vibrateOnStateChange,
      child: AppStatusLayout(
        body: GameDataBody(
          queueName: queueName,
          title: t.championSelect.title,
          description: t.championSelect.description,
          tone: .active,
          icon: Icons.shield_outlined,
          child: _BodyContent(),
        ),
      ),
    );
  }

  void _vibrateOnStateChange(
    ChampionSelectState previous,
    ChampionSelectState current,
  ) {
    ChampionAction? requiredAction(ChampionSelectState state) {
      if (state.championSelect.phase == .planning) {
        return null;
      }
      if (state.allowsAction(.pickChampion)) {
        return .pick;
      }
      if (state.allowsAction(.banChampion)) {
        return .ban;
      }
      return null;
    }

    final previousAction = requiredAction(previous);
    final currentAction = requiredAction(current);
    if (current.hasNewSwapsSince(previous)) {
      vibrateMillis(100);
    } else if (currentAction != null && currentAction != previousAction) {
      vibrateMillis(100);
    } else if (!previous.allowsAction(.lockInChampion) && current.allowsAction(.lockInChampion)) {
      hapticFeedback();
    }
  }
}

class const _BodyContent() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChampionSelectCubit>().state;
    final hasSwaps = context.select((SwapsCubit cubit) => cubit.state.hasSwaps);
    final canSelectRunes = state.allowsAction(.selectRuneSet);

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        const _ChampionSelectPhase(),

        if (hasSwaps) const SwapsCard(),
        ChampionsCard.builder(),

        AppStatusSection(
          label: t.championSelect.positionLabel,
          title: state.championSelect.position?.displayName ?? t.championSelect.unavailable,
        ),
        SpellsCard.builder(),
        if (canSelectRunes) const RunesCard(),
      ],
    );
  }
}

class const _ChampionSelectPhase() extends StatelessWidget with CountdownHaptics {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChampionSelectCubit>().state;
    final championSelect = state.championSelect;
    final effectiveTimeLeft = championSelect.timeLeft.nonNegative;
    final seconds = effectiveTimeLeft.inSecondsDouble;

    return TimeCountdown(
      key: ValueKey(championSelect.phase),
      start: max(seconds, 0.001),
      current: seconds,
      drift: 1.5,
      onTick: state.needsInput ? onCountdownTick : null,
      builder: (_, currentSeconds) => AppStatusSection(
        label: championSelect.timeLeftLabel,
        title: _formatTime(currentSeconds),
        titleFontSize: .large,
        tone: .active,
        icon: Icons.timer_outlined,
      ),
    );
  }

  String _formatTime(double seconds) {
    final timeLeft = seconds.ceil();
    final minutes = timeLeft ~/ 60;
    final remainingSeconds = (timeLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }
}

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../dependencies.dart';
import '../../i18n/strings.g.dart';
import '../common/utils.dart';
import '../game/widgets/game_data_body.dart';
import '../widgets/layout.dart';
import 'honor_cubit.dart';
import 'honor_heart.dart';

class const PostGameComponent({
  super.key,
  required final String? queueName,
}) extends StatelessWidget {
  static Widget builder({
    required PostGamePhase phase,
    required String? queueName,
  }) {
    return BlocProvider(
      create: (context) => Dependencies.honorCubit(context, phase: phase),
      child: Builder(
        builder: (context) {
          final cubit = context.read<HonorCubit>();
          return Lifecycle(
            onInit: cubit.initialize,
            onUpdate: () => cubit.updatePhase(phase),
            child: PostGameComponent(queueName: queueName),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<HonorCubit>();
    final state = cubit.state;
    final status = switch (state.phase) {
      .honor => state.actions.continueFromHonor,
      .statistics => state.actions.playAgain,
    };

    return EventsListener(
      events: cubit.events,
      onEvent: _onEvent,
      child: AppStatusLayout(
        body: switch (state.phase) {
          .honor => _HonorContent(queueName: queueName),
          .statistics => _StatisticsContent(queueName: queueName),
        },
        loading: status == .submitting,
        action: switch (state.phase) {
          .honor => AppStatusAction(
            label: t.honor.continueButton,
            onPressed: state.canContinue ? cubit.continueFromHonor : null,
          ),
          .statistics => AppStatusAction(
            label: t.gameState.playAgainButton,
            onPressed: state.canPlayAgain ? cubit.playAgain : null,
          ),
        },
      ),
    );
  }

  Future<void> _onEvent(BuildContext context, HonorEvent event) async {
    final phase = context.read<HonorCubit>().state.phase;
    final shouldVibrate = switch (event) {
      .voteConfirmed => phase == .honor,
      .honorReceived => true,
    };
    if (shouldVibrate) {
      await hapticFeedback();
    }
  }
}

class const _HonorContent({required final String? queueName}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<HonorCubit>().state;

    return GameDataBody(
      queueName: queueName,
      title: t.honor.title,
      description: t.honor.description,
      icon: Icons.favorite_border,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          if (state.ballot case var ballot?)
            _HonorsCard(
              children: [
                if (ballot.teammates.isNotEmpty) ...[
                  const _ReceivedHonorsSection(),
                  const Divider(height: 1, indent: 16, endIndent: 24),
                ],
                _HonorTeammateList(ballot: ballot),
              ],
            ),
          ?switch (state.ballotStatus) {
            .loading => const Center(child: CircularProgressIndicator()),
            .loaded => null,
            .failed => const _HonorBallotFailureSection(),
          },
          if (state.actions.vote == .failed)
            AppStatusSection(title: t.honor.voteFailed, tone: .warning),
          if (state.actions.continueFromHonor == .failed)
            AppStatusSection(title: t.honor.continueFailed, tone: .warning),
        ],
      ),
    );
  }
}

class const _StatisticsContent({required final String? queueName}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HonorCubit>();
    final (status, showReceivedHonors) = context.select((HonorCubit cubit) {
      final state = cubit.state;
      final showReceivedHonors = state.teammates.isNotEmpty || state.receivedHonors == null;
      return (state.actions.playAgain, showReceivedHonors);
    });

    return GameDataBody(
      queueName: queueName,
      title: t.gameState.statisticsTitle,
      description: t.gameState.statisticsDescription,
      icon: Icons.bar_chart_outlined,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          if (showReceivedHonors) const _HonorsCard(children: [_ReceivedHonorsSection()]),
          if (status == .failed)
            AppStatusSection(
              label: t.gameState.actionFailed,
              description: t.gameState.actionRecoveryDescription,
              tone: .warning,
              action: AppStatusAction(label: t.championSelect.retry, onPressed: cubit.playAgain),
            ),
        ],
      ),
    );
  }
}

class const _HonorsCard({required final List<Widget> children}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const .only(bottom: 8),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          Padding(
            padding: const .fromSTEB(16, 16, 24, 0),
            child: AppEyebrow(label: t.honor.cardLabel),
          ),
          ...children,
        ],
      ),
    );
  }
}

class const _HonorBallotFailureSection() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HonorCubit>();
    final canRetry = context.select((HonorCubit cubit) => cubit.state.canRetryBallot);

    return AppStatusSection(
      title: t.honor.loadFailed,
      tone: .warning,
      action: AppStatusAction(
        label: t.honor.retry,
        onPressed: canRetry ? cubit.retryBallot : null,
      ),
    );
  }
}

class const _HonorTeammateList({required final HonorBallot ballot}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final teammate in ballot.teammates)
          _HonorTeammateTile(key: ValueKey(teammate.recipientId), teammate: teammate),
        if (ballot.teammates.isNotEmpty) const AppListDivider(endIndent: 24),
        Padding(
          padding: const .fromSTEB(16, 16, 24, 8),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              _RemainingHonors(key: ValueKey(ballot.gameId), remainingVotes: ballot.remainingVotes),
              if (ballot.hasUnusableVotes) Text(t.honor.noEligibleTeammates),
            ],
          ),
        ),
      ],
    );
  }
}

class const _RemainingHonors({
  super.key,
  required final int remainingVotes,
}) extends StatefulWidget {
  @override
  State<_RemainingHonors> createState() => _RemainingHonorsState();
}

class _RemainingHonorsState extends State<_RemainingHonors> {
  late var _heartCount = widget.remainingVotes;

  @override
  void didUpdateWidget(_RemainingHonors oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep a slot for each vote as the remaining count falls.
    _heartCount = max(_heartCount, widget.remainingVotes);
  }

  @override
  Widget build(BuildContext context) {
    final spentVotes = _heartCount - widget.remainingVotes;

    return Row(
      mainAxisAlignment: .spaceBetween,
      spacing: 8,
      children: [
        Flexible(child: Text(t.honor.remainingVotes)),
        Flexible(
          child: Wrap(
            alignment: .end,
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var vote = 0; vote < _heartCount; vote++)
                HonorHeart(
                  appearance: vote < spentVotes ? .spent : .filled,
                  size: .small,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class const _HonorTeammateTile({
  super.key,
  required final HonorTeammate teammate,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HonorCubit>();
    final (canVote, isPending) = context.select((HonorCubit cubit) {
      final state = cubit.state;
      return (state.canVote, state.isVotePending(teammate.recipientId));
    });
    final enabled = canVote && !teammate.honored;

    return ListTile(
      title: Text(teammate.playerName),
      subtitle: Text(teammate.championName),
      enabled: enabled,
      onTap: enabled ? () => cubit.honorTeammate(teammate.recipientId) : null,
      trailing: HonorHeart(
        appearance: switch ((isPending, teammate.honored)) {
          (true, _) => .pending,
          (false, true) => .filled,
          (false, false) => .outline,
        },
      ),
    );
  }
}

class const _ReceivedHonorsSection() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final (received, status, phase) = context.select((HonorCubit cubit) {
      final state = cubit.state;
      return (state.receivedHonors, state.receivedHonorsStatus, state.phase);
    });
    final teammates = context.select((HonorCubit cubit) => cubit.state.teammates);
    final showStatus = phase == .honor || received == null;
    final statusMessage = switch ((showStatus, status)) {
      (true, .loading) => t.honor.receivedLoading,
      (true, .failed) => t.honor.receivedUnavailable,
      _ => null,
    };

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        ListTile(
          title: Text(t.honor.receivedTitle, maxLines: 1, overflow: .ellipsis),
          trailing: _ReceivedHonorIndicators(
            teammates: teammates,
            senderIds: received?.teammateIds ?? const [],
          ),
        ),
        if (statusMessage case var message?)
          Padding(
            padding: const .fromSTEB(16, 0, 24, 8),
            child: Text(message),
          ),
      ],
    );
  }
}

class const _ReceivedHonorIndicators({
  required final List<HonorPlayer> teammates,
  required final List<String> senderIds,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      spacing: 8,
      children: [
        for (final teammate in teammates)
          Tooltip(
            key: ValueKey(teammate.id),
            message: teammate.name,
            child: HonorHeart(appearance: senderIds.contains(teammate.id) ? .filled : .outline),
          ),
      ],
    );
  }
}

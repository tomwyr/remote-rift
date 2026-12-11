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

class const HonorComponent({super.key, final String? queueName}) extends StatelessWidget {
  static Widget builder({required String? queueName}) {
    return BlocProvider(
      create: Dependencies.honorCubit,
      child: HonorComponent(queueName: queueName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HonorCubit>();
    final (isContinuing, canContinue) = context.select(
      (HonorCubit cubit) =>
          (cubit.state.actions.continueFromHonor == .submitting, cubit.state.canContinue),
    );

    return Lifecycle(
      onInit: cubit.initialize,
      child: EventsListener(
        events: cubit.events,
        onEvent: _onEvent,
        child: AppStatusLayout(
          body: GameDataBody(
            queueName: queueName,
            title: t.honor.title,
            description: t.honor.description,
            icon: Icons.favorite_border,
            child: const _HonorBallotContent(),
          ),
          loading: isContinuing,
          action: AppStatusAction(
            label: t.honor.continueButton,
            onPressed: canContinue ? cubit.continueFromHonor : null,
          ),
        ),
      ),
    );
  }

  Future<void> _onEvent(BuildContext context, HonorEvent event) async {
    if (event == .voteConfirmed) {
      await hapticFeedback();
    }
  }
}

class const _HonorBallotContent() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<HonorCubit>().state;

    return Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        if (state.ballot case var ballot?) _HonorTeammateList(ballot: ballot),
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
        if (ballot.remainingVotes == 0)
          Text(t.honor.noVotesLeft)
        else ...[
          Text(t.honor.remainingVotes(count: ballot.remainingVotes)),
          if (!ballot.hasEligibleTeammates) Text(t.honor.noEligibleTeammates),
        ],
        for (final teammate in ballot.teammates) _HonorTeammateTile(teammate: teammate),
      ],
    );
  }
}

class const _HonorTeammateTile({required final HonorTeammate teammate}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HonorCubit>();
    final (canVote, isPending) = context.select((HonorCubit cubit) {
      final state = cubit.state;
      return (state.canVote, state.actions.pendingRecipientId == teammate.recipientId);
    });
    final enabled = canVote && !teammate.honored;
    final colors = context.remoteRiftTheme.colorScheme;

    return ListTile(
      title: Text(teammate.playerName),
      subtitle: Text(teammate.championName),
      enabled: enabled,
      onTap: enabled ? () => cubit.honorTeammate(teammate.recipientId) : null,
      trailing: switch (teammate) {
        _ when isPending => const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        HonorTeammate(honored: true) => Icon(Icons.favorite, color: colors.cyan),
        _ => const Icon(Icons.favorite_border),
      },
    );
  }
}

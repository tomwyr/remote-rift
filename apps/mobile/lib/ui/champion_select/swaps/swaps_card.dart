import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../data/models.dart';
import '../../../i18n/strings.g.dart';
import '../../widgets/layout.dart';
import '../champion_select_cubit.dart';
import 'swaps_cubit.dart';

class const SwapsCard({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final requests = context.select((SwapsCubit cubit) => cubit.state.requests);

    return AppSectionCard(
      label: t.championSelect.swapsLabel,
      children: [
        for (var (index, request) in requests.indexed) ...[
          if (index > 0) const Divider(height: 1),
          _SwapRow(key: ValueKey(request.swapKey), request: request),
        ],
      ],
    );
  }
}

class const _SwapRow({super.key, required final SwapRequest request}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = t.championSelect;
    final (label, exchange) = switch (request) {
      PickOrderSwap(:var current, :var proposed) => (
        strings.swapPickOrder,
        strings.swapPicks(current: current, proposed: proposed),
      ),
      RoleSwap(:var current, :var proposed) => (
        strings.swapRole,
        '${current.displayName} → ${proposed.displayName}',
      ),
    };
    final theme = Theme.of(context);
    final failed = context.select((SwapsCubit cubit) => cubit.state.statusOf(request) == .failed);

    return Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        Text(strings.swapSender(sender: request.sender)),
        Text(exchange, style: theme.textTheme.titleLarge),
        if (failed) Text(strings.swapFailed, style: TextStyle(color: theme.colorScheme.error)),
        _SwapActions(request: request),
      ],
    );
  }
}

class const _SwapActions({required final SwapRequest request}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SwapsCubit>();
    final strings = t.championSelect;
    final available = context.select(
      (ChampionSelectCubit cubit) => cubit.state.allowsAction(.respondToSwap),
    );
    final status = context.select((SwapsCubit cubit) => cubit.state.statusOf(request));
    final enabled = available && status.enabled;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton(
          onPressed: enabled ? () => cubit.respond(request, .accept) : null,
          child: status == .accepting ? const AppSpinner() : Text(strings.swapAccept),
        ),
        OutlinedButton(
          onPressed: enabled ? () => cubit.respond(request, .decline) : null,
          child: status == .declining ? const AppSpinner() : Text(strings.swapDecline),
        ),
      ],
    );
  }
}

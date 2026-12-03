import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_core/remote_rift_core.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:remote_rift_utils/remote_rift_utils.dart';

import '../../../data/models.dart';
import '../../../i18n/strings.g.dart';
import '../../widgets/app_bottom_sheet.dart';
import '../../widgets/layout.dart';
import '../game_cubit.dart';

class const GameQueueSelectionButton({
  super.key,
  required final bool loading,
  required final List<GameQueue> availableQueues,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.remoteRiftTheme.colorScheme;

    return TextButton.icon(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 40),
        tapTargetSize: .shrinkWrap,
        padding: const .symmetric(horizontal: 10, vertical: 6),
        foregroundColor: colors.navy,
        shape: RoundedRectangleBorder(
          borderRadius: .circular(10),
          side: BorderSide(color: colors.navy.withValues(alpha: 0.45)),
        ),
      ),
      onPressed: !loading && availableQueues.isNotEmpty
          ? () => GameQueueSelectionModal.selectAndUpdateQueue(
              context,
              availableQueues: availableQueues,
            )
          : null,
      icon: const Icon(Icons.tune, size: 18),
      label: Text(t.gameQueue.selectButton),
    );
  }
}

class const GameQueueSelectionModal({
  super.key,
  required final List<GameQueue> availableQueues,
}) extends StatelessWidget {
  static Future<void> selectAndUpdateQueue(
    BuildContext context, {
    required List<GameQueue> availableQueues,
  }) async {
    final cubit = context.read<GameCubit>();
    final queue = await show(context, availableQueues: availableQueues);
    if (queue != null && context.mounted) {
      cubit.createLobby(queueId: queue.id);
    }
  }

  static Future<GameQueue?> show(
    BuildContext context, {
    required List<GameQueue> availableQueues,
  }) async {
    final cubit = context.read<GameCubit>();

    return await AppBottomSheet.show<GameQueue>(
      context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: GameQueueSelectionModal(availableQueues: availableQueues),
      ),
    );
  }

  void _selectAndPop(BuildContext context, GameQueue queue) {
    final cubit = context.read<GameCubit>();
    cubit.createLobby(queueId: queue.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sections = _resolveData();

    return AppBottomSheet(
      title: t.gameQueue.selectionTitle,
      eyebrow: t.home.gameModeLabel,
      child: Expanded(
        child: ListView(
          padding: .zero,
          children: [
            for (var (index, (:title, :queues)) in sections.indexed) ...[
              if (index > 0) const SizedBox(height: 12),
              _QueuesSection(
                title: title,
                queues: queues,
                onSelect: (queue) => _selectAndPop(context, queue),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<({String title, Iterable<GameQueue> queues})> _resolveData() {
    final aiQueues = availableQueues.where((queue) => queue.category == .ai);
    final pvpQueues = availableQueues
        .where((queue) => queue.category == .pvp)
        .groupedBy((queue) => queue.group)
        .mapValues(
          (queues) => queues.orderedBy((queue) => queue.enabled ? 0 : 1),
        )
        .records
        .orderedBy((item) => item.$1.orderRank);

    return [
      for (var (group, queues) in pvpQueues) (title: group.displayName, queues: queues),
      if (aiQueues.isNotEmpty) (title: t.gameQueue.selectionAiTitle, queues: aiQueues),
    ];
  }
}

class const _QueuesSection({
  required final String title,
  required final Iterable<GameQueue> queues,
  required final ValueChanged<GameQueue> onSelect,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .only(bottom: 6),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: .w800,
              letterSpacing: 0.9,
            ),
          ),
        ),

        for (var queue in queues)
          Column(
            children: [
              ListTile(
                contentPadding: const .symmetric(horizontal: 16),
                enabled: queue.enabled,
                visualDensity: .standard,
                onTap: () => onSelect(queue),
                title: Text(queue.name),
                trailing: queue.enabled ? const Icon(Icons.chevron_right) : const Icon(Icons.block),
              ),
              if (queue != queues.last) const AppListDivider(),
            ],
          ),
      ],
    );
  }
}

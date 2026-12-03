import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

class const AppBottomSheet({
  super.key,
  required final String title,
  required final Widget child,
  final String? description,
  final String? eyebrow,
}) extends StatelessWidget {
  static Future<T?> show<T>(BuildContext context, {required WidgetBuilder builder}) async {
    final heightRatio = switch (MediaQuery.orientationOf(context)) {
      .portrait => 0.7,
      .landscape => 0.85,
    };
    final maxHeight = MediaQuery.sizeOf(context).height * heightRatio;

    return await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: maxHeight, minWidth: .infinity),
      builder: builder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = context.remoteRiftTheme.colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const .fromLTRB(20, 4, 20, 12),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            if (eyebrow case var eyebrow?) ...[
              Text(
                eyebrow.toUpperCase(),
                style: textTheme.labelSmall?.copyWith(
                  color: colors.gold,
                  fontWeight: .w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 5),
            ],
            Text(title, style: textTheme.headlineSmall),
            if (description case var description?) ...[
              const SizedBox(height: 5),
              Text(description),
            ],
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

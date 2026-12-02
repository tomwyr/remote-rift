import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import 'fit_viewport_scroll_view.dart';

class const AppStatusLayout({
  super.key,
  final String? title,
  final String? description,
  final Widget? body,
  final bool loading = false,
  final AppStatusTone tone = .neutral,
  final IconData? icon,
  final AppStatusAction? action,
  final AppStatusAction? secondaryAction,
}) extends StatelessWidget {
  this
    : assert(
        title != null || description == null,
        'Description must not be provided unless the title is set.',
      );

  @override
  Widget build(BuildContext context) {
    final bottomContent = _bottomContent(context);

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Expanded(
          child: FitViewportScrollView(
            padding: const .fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: .stretch,
              mainAxisAlignment: .spaceBetween,
              children: [
                _topContent(context),
                ?bottomContent,
              ],
            ),
          ),
        ),
        const Padding(
          padding: .fromLTRB(20, 8, 20, 12),
          child: AppVersion(),
        ),
      ],
    );
  }

  Widget _topContent(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        if (title case var title?)
          AppStatusSection(
            title: title,
            titleFontSize: .large,
            description: description,
            tone: tone,
            icon: icon,
          ),
        if (body case var body?) ...[SizedBox(height: 12), body],
      ],
    );
  }

  Widget? _bottomContent(BuildContext context) {
    final hasAction = action != null || secondaryAction != null;

    if (!loading && !hasAction) return null;

    return Column(
      crossAxisAlignment: .start,
      children: [
        SizedBox(height: 12),
        if (loading)
          Center(child: CircularProgressIndicator())
        else if (hasAction) ...[
          if (action case AppStatusAction(:var label, :var onPressed)) ...[
            SizedBox(height: 12),
            ElevatedButton(onPressed: onPressed, child: Text(label)),
          ],
          if (secondaryAction case AppStatusAction(
            :var label,
            :var onPressed,
          )) ...[
            SizedBox(height: 12),
            OutlinedButton(onPressed: onPressed, child: Text(label)),
          ],
        ],
      ],
    );
  }
}

class AppStatusAction({
  required final String label,
  required final VoidCallback? onPressed,
});

enum AppStatusTone { neutral, active, ready, warning, error }

enum AppStatusSectionTitleSize { medium, large }

class const AppCard({
  super.key,
  required final Widget child,
  final EdgeInsets? padding,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.remoteRiftTheme.colorScheme;

    return Container(
      width: .infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.navy.withValues(alpha: 0.025),
        border: .all(color: colors.navy.withValues(alpha: 0.12)),
        borderRadius: .circular(16),
      ),
      child: Material(type: .transparency, child: child),
    );
  }
}

class const AppSectionCard({
  super.key,
  required final String label,
  required final List<Widget> children,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.remoteRiftTheme.colorScheme;

    return AppCard(
      padding: const .all(20),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          AppEyebrow(label: label, accent: colors.gold),
          ...children,
        ],
      ),
    );
  }
}

class const AppListDivider({super.key, final double endIndent = 16}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: endIndent,
      color: context.remoteRiftTheme.colorScheme.navy.withValues(alpha: 0.12),
    );
  }
}

class const AppStatusSection({
  super.key,
  final String? label,
  final String? title,
  final Widget? titlePlaceholder,
  final AppStatusSectionTitleSize titleFontSize = .medium,
  final String? description,
  final AppStatusTone tone = .neutral,
  final IconData? icon,
  final AppStatusAction? action,
}) extends StatelessWidget {
  this
    : assert(
        title != null || titlePlaceholder != null,
        'Either the title or title placeholder must be provided.',
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final colors = context.remoteRiftTheme.colorScheme;
    final accent = switch (tone) {
      .neutral => colors.gold,
      .active => colors.cyan,
      .ready => colors.ready,
      .warning => colors.warning,
      .error => colors.error,
    };

    return AppCard(
      padding: const .all(16),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          if (label case var label?) ...[
            AppEyebrow(label: label),
            const SizedBox(height: 8),
          ],
          if (title case var title?)
            Row(
              crossAxisAlignment: .start,
              children: [
                if (icon case var icon?) ...[
                  _StatusSectionIcon(icon: icon, color: accent),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: switch (titleFontSize) {
                      .medium => textTheme.titleLarge,
                      .large => textTheme.headlineMedium,
                    },
                  ),
                ),
              ],
            )
          else if (titlePlaceholder case var titleWidget?) ...[
            const SizedBox(height: 2),
            titleWidget,
          ],
          if (description case var description?) ...[
            const SizedBox(height: 8),
            Text(
              description,
              style: textTheme.bodyLarge?.copyWith(height: 1.4),
            ),
          ],
          if (action case AppStatusAction(:final label, :final onPressed)) ...[
            const SizedBox(height: 16),
            Align(
              alignment: .centerRight,
              child: ElevatedButton(onPressed: onPressed, child: Text(label)),
            ),
          ],
        ],
      ),
    );
  }
}

class const _StatusSectionIcon({
  required final IconData icon,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const .all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: .circular(10),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

import '../theme/theme_extension.dart';

enum AppNotificationType { success, error, info }

class const AppNotifications({
  super.key,
  required final Widget child,
}) extends StatelessWidget {
  static void show(
    BuildContext context, {
    required AppNotificationType type,
    required String title,
    String? description,
  }) {
    final colors = context.remoteRiftTheme.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final icon = switch (type) {
      .success => Icons.check_rounded,
      .error => Icons.error_outline_rounded,
      .info => Icons.info_outline_rounded,
    };
    final color = switch (type) {
      .success => colors.success,
      .error => colors.error,
      .info => colors.navy,
    };

    toastification.show(
      context: context,
      alignment: .bottomCenter,
      autoCloseDuration: const Duration(seconds: 5),
      animationDuration: const Duration(milliseconds: 250),
      type: switch (type) {
        .success => .success,
        .error => .error,
        .info => .info,
      },
      style: .flat,
      icon: Icon(icon, color: color, size: 22),
      primaryColor: color,
      backgroundColor: colors.canvas,
      foregroundColor: colors.navy,
      title: Text(
        title,
        style: textTheme.titleSmall?.copyWith(fontWeight: .w600),
      ),
      description: switch (description) {
        var message? => Text(message, style: textTheme.bodySmall?.copyWith(height: 1.42)),
        null => null,
      },
      padding: const .all(12),
      margin: const .all(8),
      borderRadius: .circular(16),
      borderSide: BorderSide(color: colors.navy.withValues(alpha: 0.12)),
      boxShadow: [
        BoxShadow(
          color: colors.navy.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
      showProgressBar: false,
      closeOnClick: true,
      dragToClose: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(child: child);
  }
}

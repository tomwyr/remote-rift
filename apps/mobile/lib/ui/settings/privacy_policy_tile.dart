import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dependencies.dart';
import '../../i18n/strings.g.dart';

class const PrivacyPolicyTile({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: .zero,
      minTileHeight: 48,
      title: Text(t.settings.privacyPolicy),
      trailing: const Icon(Icons.open_in_new),
      onTap: () => _openPrivacyPolicy(context),
    );
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    try {
      final url = Uri.parse(Dependencies.appConfig.privacyPolicyUrl);
      final opened = await launchUrl(url, mode: .externalApplication);
      if (opened) return;
    } catch (_) {
      // Browser launch errors are recoverable because users can retry from Settings.
    }
    if (context.mounted) {
      AppNotifications.show(context, type: .error, title: t.settings.privacyPolicyOpenFailed);
    }
  }
}

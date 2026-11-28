import 'package:flutter/material.dart';

import '../../i18n/strings.g.dart';
import '../widgets/layout.dart';
import 'privacy_policy_tile.dart';

class const AboutCard({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppSectionCard(label: t.settings.about, children: const [PrivacyPolicyTile()]);
  }
}

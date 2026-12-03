import 'package:flutter/material.dart';

import '../../../i18n/strings.g.dart';
import '../../widgets/layout.dart';

class const ChampionSelectCatalogFailure({
  super.key,
  required final VoidCallback onRetry,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        AppStatusSection(
          title: t.championSelect.catalogFailureTitle,
          description: t.championSelect.catalogFailed,
          tone: .error,
          icon: Icons.error_outline,
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: onRetry, child: Text(t.championSelect.retry)),
      ],
    );
  }
}

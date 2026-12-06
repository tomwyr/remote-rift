import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../i18n/strings.g.dart';
import '../../widgets/layout.dart';
import 'runes_cubit.dart';
import 'runes_sheet.dart';

class const RunesCard({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final name = context.select((RunesCubit cubit) => cubit.state.session.runeSet?.name);

    return InkWell(
      onTap: () => RunesSheet.show(context),
      borderRadius: const .all(.circular(16)),
      child: AppStatusSection(
        label: t.runes.label,
        title: name ?? t.championSelect.unavailable,
      ),
    );
  }
}

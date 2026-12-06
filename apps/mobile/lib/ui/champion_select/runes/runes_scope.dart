import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../dependencies.dart';
import '../champion_select_cubit.dart';
import '../champion_select_state.dart';
import 'runes_cubit.dart';

class const RunesScope({super.key, required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = context.read<ChampionSelectCubit>();
        return Dependencies.runesCubit(context, session: .from(cubit.state.championSelect));
      },
      child: BlocListener<ChampionSelectCubit, ChampionSelectState>(
        listener: (context, state) {
          final cubit = context.read<RunesCubit>();
          cubit.updateSession(.from(state.championSelect));
        },
        child: child,
      ),
    );
  }
}

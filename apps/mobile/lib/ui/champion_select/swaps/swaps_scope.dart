import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../../dependencies.dart';
import '../../common/utils.dart';
import '../champion_select_cubit.dart';
import '../champion_select_state.dart';
import 'swaps_cubit.dart';

class const SwapsScope({super.key, required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final session = context.read<ChampionSelectCubit>().state.championSelect;
        return Dependencies.swapsCubit(context, requests: session.swaps);
      },
      child: _SwapsListener(child: child),
    );
  }
}

class const _SwapsListener({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SwapsCubit>();

    return BlocListener<ChampionSelectCubit, ChampionSelectState>(
      listener: (_, state) => cubit.updateRequests(state.championSelect.swaps),
      child: EventsListener(
        events: cubit.events,
        onEvent: (_, event) {
          switch (event) {
            case .responseCompleted:
              hapticFeedback();
          }
        },
        child: child,
      ),
    );
  }
}

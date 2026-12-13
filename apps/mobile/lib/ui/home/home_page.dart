import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../dependencies.dart';
import '../../i18n/strings.g.dart';
import '../common/assets.dart';
import '../connection/connection_component.dart';
import '../connection/connection_cubit.dart';
import '../connection/connection_state.dart';
import '../game/game_component.dart';
import '../settings/settings_page.dart';

class const HomePage({super.key}) extends StatelessWidget {
  static Widget builder() {
    return BlocProvider(
      create: Dependencies.connectionCubit,
      child: HomePage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: .w600);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        leading: Padding(
          padding: context.remoteRiftTheme.appBarLeadingPadding,
          child: Image.asset(Assets.logo),
        ),
        title: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          spacing: 2,
          children: [
            Text(t.app.title, style: titleStyle, maxLines: 1, overflow: .ellipsis),
            const _ConnectionStatus(),
          ],
        ),
        actions: const [_SettingsButton()],
      ),
      body: SafeArea(
        top: false,
        child: ConnectionComponent(
          connectedBuilder: (_) => GameComponent.builder(),
        ),
      ),
    );
  }
}

class const _SettingsButton() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: t.settings.title,
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => SettingsPage.show(context),
    );
  }
}

class const _ConnectionStatus() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ConnectionCubit>().state;
    final theme = Theme.of(context);
    final colors = context.remoteRiftTheme.colorScheme;
    final iconColor = switch (state) {
      Connected() => colors.ready,
      Connecting() || Initial() => colors.gold,
      _ => theme.disabledColor,
    };
    final label = state.statusLabel;

    return Row(
      mainAxisSize: .min,
      spacing: 6,
      children: [
        Icon(
          state is Connected ? Icons.wifi_rounded : Icons.wifi_off_rounded,
          color: iconColor,
          size: 16,
        ),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: .ellipsis,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';

import '../../i18n/strings.g.dart';
import '../connection/connection_scope.dart';
import '../home/home_page.dart';
import '../mcp/mcp_scope.dart';
import '../update/update_component.dart';

class const App({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: t.app.title,
      theme: RemoteRiftTheme.light(buttonVariant: .small),
      builder: (context, child) => RemoteRiftTheme.builder(
        child: AppNotifications(
          child: ConnectionScope(
            child: UpdateComponent.builder(
              child: McpScope(child: child!),
            ),
          ),
        ),
      ),
      home: HomePage(),
    );
  }
}

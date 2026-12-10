import 'package:flutter/material.dart';

/// Shows indeterminate progress and reserves the same space while inactive.
class const AppProgressIndicator({
  super.key,
  required final bool active,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final height = ProgressIndicatorTheme.of(context).linearMinHeight ?? 4;

    return SizedBox(
      width: .infinity,
      height: height,
      child: active ? const LinearProgressIndicator() : null,
    );
  }
}

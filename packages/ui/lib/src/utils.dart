import 'package:flutter/widgets.dart';

/// Runs [callback] at the end of the current or next frame.
void runPostFrame(VoidCallback callback) {
  WidgetsBinding.instance.addPostFrameCallback((_) => callback());
}

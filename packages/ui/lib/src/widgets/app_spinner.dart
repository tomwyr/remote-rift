import 'package:flutter/material.dart';

class const AppSpinner({super.key, final AppSpinnerSize size = .medium}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size.dimension,
      child: const CircularProgressIndicator(strokeWidth: 2),
    );
  }
}

enum AppSpinnerSize {
  small,
  medium,
  large;

  double get dimension => switch (this) {
    .small => 12,
    .medium => 16,
    .large => 20,
  };
}

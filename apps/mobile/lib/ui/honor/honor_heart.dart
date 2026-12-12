import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:time/time.dart';

class const HonorHeart({
  super.key,
  required final HonorHeartAppearance appearance,
  final HonorHeartSize size = .regular,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final dimension = size.dimension;
    final color = context.remoteRiftTheme.colorScheme.cyan;

    return Stack(
      alignment: .center,
      children: [
        if (appearance == .spent)
          Icon(Icons.favorite_border, size: dimension, color: Theme.of(context).disabledColor),
        AnimatedSwitcher(
          duration: 180.milliseconds,
          transitionBuilder: _transition,
          child: SizedBox.square(
            key: ValueKey(appearance),
            dimension: dimension,
            child: switch (appearance) {
              .outline => Icon(Icons.favorite_border, size: dimension),
              .filled => Icon(Icons.favorite, size: dimension, color: color),
              .spent => null,
              .pending => Center(
                child: SizedBox.square(
                  dimension: dimension - 4,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            },
          ),
        ),
      ],
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: child.key == const ValueKey(HonorHeartAppearance.filled)
          ? ScaleTransition(scale: animation.drive(Tween(begin: 0.9, end: 1.0)), child: child)
          : child,
    );
  }
}

enum HonorHeartAppearance { outline, filled, spent, pending }

enum HonorHeartSize {
  small,
  regular;

  double get dimension => switch (this) {
    .small => 16,
    .regular => 24,
  };
}

import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:time/time.dart';

class const HonorHeart({
  super.key,
  required final HonorHeartAppearance appearance,
  final HonorHeartSize size = .regular,
  final bool visible = true,
  final EdgeInsetsGeometry padding = .zero,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final dimension = size.dimension;
    final color = context.remoteRiftTheme.colorScheme.cyan;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: visible ? 1 : 0),
      duration: 180.milliseconds,
      curve: Curves.easeOut,
      builder: (context, visibility, child) {
        if (visibility == 0) return const SizedBox.shrink();
        return Opacity(
          opacity: visibility,
          child: Transform.scale(scale: 0.9 + 0.1 * visibility, child: child),
        );
      },
      child: Padding(
        padding: padding,
        child: AnimatedSwitcher(
          duration: 180.milliseconds,
          child: SizedBox.square(
            key: ValueKey(appearance),
            dimension: dimension,
            child: switch (appearance) {
              .outline => Icon(Icons.favorite_border, size: dimension),
              .filled => Icon(Icons.favorite, size: dimension, color: color),
              .pending => Center(
                child: SizedBox.square(
                  dimension: dimension - 4,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            },
          ),
        ),
      ),
    );
  }
}

enum HonorHeartAppearance { outline, filled, pending }

enum HonorHeartSize {
  small,
  regular;

  double get dimension => switch (this) {
    .small => 16,
    .regular => 24,
  };
}

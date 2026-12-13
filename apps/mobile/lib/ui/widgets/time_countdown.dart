import 'package:flutter/material.dart';
import 'package:remote_rift_ui/remote_rift_ui.dart';
import 'package:time/time.dart';

typedef TimeCountdownBuilder = Widget Function(double progress, double seconds);

class const TimeCountdown({
  super.key,
  required final double start,
  required final double current,
  required final double drift,
  required final TimeCountdownBuilder builder,
  final ValueChanged<Duration>? onTick,
}) extends StatefulWidget {
  this
    : assert(
        current >= 0 && start > 0 && current <= start,
        'Current time cannot be negative or exceed start.',
      );

  @override
  State<TimeCountdown> createState() => _TimeCountdownState();
}

class _TimeCountdownState extends State<TimeCountdown> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _animationStart;
  int? _lastSecond;
  var _tickScheduled = false;

  // The controller value is normalized to the start value used when it was synchronized.
  double get _controllerCurrent => _controller.value * _animationStart;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)..addListener(_onAnimationChanged);
    _synchronizeController();
  }

  @override
  void didUpdateWidget(covariant TimeCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current) {
      final currentDiff = (widget.current - _controllerCurrent).abs();
      if (currentDiff > widget.drift) {
        _synchronizeController();
      }
    }
    _scheduleTick();
  }

  void _onAnimationChanged() {
    setState(() {});
    _scheduleTick();
  }

  void _scheduleTick() {
    if (widget.onTick == null || _tickScheduled || _controllerCurrent.ceil() == _lastSecond) return;

    _tickScheduled = true;
    runPostFrame(_notifyTick);
  }

  void _notifyTick() {
    if (!mounted) return;

    _tickScheduled = false;
    final seconds = _controllerCurrent.ceil();
    final previous = _lastSecond;
    _lastSecond = seconds;
    if (previous == null || seconds < previous) {
      widget.onTick?.call(seconds.seconds);
    }
  }

  void _synchronizeController() {
    _animationStart = widget.start;
    _controller
      ..stop()
      ..duration = _animationStart.seconds
      ..value = widget.current / _animationStart
      ..reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(_controller.value, _controllerCurrent);
  }
}

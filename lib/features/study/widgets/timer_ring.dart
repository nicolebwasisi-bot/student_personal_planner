import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/animations/breathing_pulse.dart';

/// The dial around the stopwatch. A quiet static ring plus a short arc
/// that sweeps around continuously while a session is active, so the
/// screen reads as "recording" without a generic spinner.
class TimerRing extends StatefulWidget {
  const TimerRing({super.key, required this.isRunning, required this.child});

  final bool isRunning;
  final Widget child;

  @override
  State<TimerRing> createState() => _TimerRingState();
}

class _TimerRingState extends State<TimerRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3));
    if (widget.isRunning) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant TimerRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isRunning) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 240,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(240, 240),
            painter: _RingPainter(baseColor: theme.dividerColor),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              size: const Size(240, 240),
              painter: _SweepPainter(progress: _controller.value, active: widget.isRunning),
            ),
          ),
          BreathingPulse(active: widget.isRunning, child: widget.child),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.baseColor});
  final Color baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(size.center(Offset.zero), size.width / 2 - 4, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.baseColor != baseColor;
}

class _SweepPainter extends CustomPainter {
  _SweepPainter({required this.progress, required this.active});
  final double progress;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    if (!active) return;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 4);
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [AppColors.amber.withValues(alpha: 0), AppColors.amber],
        startAngle: 0,
        endAngle: math.pi * 0.6,
        transform: GradientRotation(progress * 2 * math.pi),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, progress * 2 * math.pi, math.pi * 0.6, false, paint);
  }

  @override
  bool shouldRepaint(covariant _SweepPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.active != active;
}

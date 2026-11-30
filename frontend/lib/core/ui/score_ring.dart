import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ScoreRing extends StatelessWidget {
  final double score;
  final double size;
  final Color? color;
  final TextStyle? textStyle;
  final bool animate;

  const ScoreRing({
    super.key,
    required this.score,
    this.size = 64,
    this.color,
    this.textStyle,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = color ?? palette.accent;
    final clamped = score.clamp(0.0, 1.0);

    Widget ring(double value) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(
                progress: value,
                color: tint,
                trackColor: palette.line.withValues(alpha: palette.isDark ? 0.55 : 0.7),
                strokeWidth: math.max(4, size * 0.075),
              ),
            ),
            Text(
              '${(value * 100).round()}',
              style: (textStyle ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.26,
                height: 1,
              ),
            ),
          ],
        ),
      );
    }

    if (!animate) return ring(clamped);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => ring(value),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [color, Color.lerp(color, Colors.white, 0.35)!],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

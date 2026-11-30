import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Theme-aware brand mark: a hanger silhouette that doubles as the letter "A".
/// It is drawn in code (rather than a bitmap), so its colors interpolate with the
/// animated [ThemeData] when the user switches palettes.
class BrandMark extends StatefulWidget {
  final double size;
  final bool animated;

  const BrandMark({super.key, this.size = 56, this.animated = true});

  @override
  State<BrandMark> createState() => _BrandMarkState();
}

class _BrandMarkState extends State<BrandMark> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animated) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mark = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.size * 0.24),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: palette.isDark ? 0.28 : 0.24),
            blurRadius: widget.size * 0.3,
            offset: Offset(0, widget.size * 0.12),
          ),
        ],
      ),
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _AtelierMarkPainter(palette: palette),
      ),
    );

    if (!widget.animated) return mark;

    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.9, end: 1).animate(curve),
        child: mark,
      ),
    );
  }
}

class _AtelierMarkPainter extends CustomPainter {
  final AppPalette palette;

  _AtelierMarkPainter({required this.palette});

  double _x(double value, double side) => value * side;
  double _y(double value, double side) => value * side;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & Size.square(side);
    final radius = Radius.circular(side * 0.24);

    final background = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.accent,
          Color.lerp(palette.accent, palette.ink, 0.32)!,
        ],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), background);

    final innerBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, side * 0.008)
      ..color = palette.accentInk.withValues(alpha: 0.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(side * 0.045), Radius.circular(side * 0.2)),
      innerBorder,
    );

    final strokeWidth = math.max(1.5, side * 0.036);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = palette.accentInk;

    final hanger = Path()
      ..moveTo(_x(0.28, side), _y(0.72, side))
      ..lineTo(_x(0.50, side), _y(0.33, side))
      ..lineTo(_x(0.72, side), _y(0.72, side))
      ..moveTo(_x(0.375, side), _y(0.575, side))
      ..lineTo(_x(0.625, side), _y(0.575, side))
      ..moveTo(_x(0.50, side), _y(0.33, side))
      ..lineTo(_x(0.50, side), _y(0.265, side))
      ..cubicTo(
        _x(0.50, side),
        _y(0.225, side),
        _x(0.548, side),
        _y(0.205, side),
        _x(0.578, side),
        _y(0.228, side),
      )
      ..cubicTo(
        _x(0.608, side),
        _y(0.252, side),
        _x(0.585, side),
        _y(0.286, side),
        _x(0.555, side),
        _y(0.286, side),
      );
    canvas.drawPath(hanger, ink);

    final sparkle = Paint()..color = palette.butter;
    _drawSparkle(canvas, _x(0.785, side), _y(0.235, side), side * 0.062, sparkle);
    canvas.drawCircle(
      Offset(_x(0.845, side), _y(0.305, side)),
      side * 0.014,
      Paint()..color = palette.butter.withValues(alpha: 0.72),
    );
  }

  void _drawSparkle(Canvas canvas, double cx, double cy, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (math.pi / 4) * i - math.pi / 2;
      final r = i.isEven ? radius : radius * 0.25;
      final point = Offset(cx + math.cos(angle) * r, cy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AtelierMarkPainter oldDelegate) => oldDelegate.palette != palette;
}

class BrandLogo extends StatelessWidget {
  final double markSize;
  final bool showWordmark;
  final bool inverted;
  final Axis axis;
  final CrossAxisAlignment alignment;
  final bool animatedMark;

  const BrandLogo({
    super.key,
    this.markSize = 52,
    this.showWordmark = true,
    this.inverted = false,
    this.axis = Axis.horizontal,
    this.alignment = CrossAxisAlignment.start,
    this.animatedMark = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = inverted ? Colors.white : palette.ink;
    final muted = inverted ? Colors.white.withValues(alpha: 0.62) : palette.muted;

    final mark = BrandMark(size: markSize, animated: animatedMark);
    if (!showWordmark) return mark;

    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        Text(
          'ATELIER',
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: markSize * 0.42,
            height: 1,
            letterSpacing: markSize * 0.075,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        SizedBox(height: markSize * 0.11),
        Text(
          'SMART WARDROBE',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: markSize * 0.135,
            letterSpacing: markSize * 0.045,
            fontWeight: FontWeight.w700,
            color: muted,
          ),
        ),
      ],
    );

    if (axis == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignment,
        children: [
          mark,
          SizedBox(height: markSize * 0.28),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: markSize * 0.28),
        wordmark,
      ],
    );
  }
}

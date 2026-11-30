import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'brand.dart';

class SoftBackdrop extends StatelessWidget {
  final Widget child;
  final bool showGlow;

  const SoftBackdrop({super.key, required this.child, this.showGlow = true});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.background,
                  Color.lerp(palette.background, palette.surfaceAlt, 0.55)!,
                  palette.background,
                ],
              ),
            ),
          ),
        ),
        if (showGlow) ...[
          Positioned(
            top: -160,
            right: -120,
            width: 420,
            height: 420,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.accent.withValues(alpha: palette.isDark ? 0.18 : 0.14),
                      palette.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -180,
            left: -140,
            width: 440,
            height: 440,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.sage.withValues(alpha: palette.isDark ? 0.16 : 0.12),
                      palette.sage.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        Positioned.fill(child: child),
      ],
    );
  }
}

class PageFrame extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  const PageFrame({
    super.key,
    required this.child,
    this.maxWidth = 1180,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class PressableScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.975,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final targetScale = _pressed
        ? widget.scale
        : _hovered
            ? 1.012
            : 1.0;

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: enabled ? (_) => setState(() => _hovered = false) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: targetScale,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

class AtelierCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final Border? border;
  final double radius;
  final bool shadow;
  final Clip clipBehavior;

  const AtelierCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.gradient,
    this.color,
    this.border,
    this.radius = 28,
    this.shadow = true,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? palette.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border ?? Border.all(color: palette.line.withValues(alpha: 0.65)),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: palette.isDark ? 0.26 : 0.055),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: palette.isDark ? 0.03 : 0.5),
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ]
            : null,
      ),
      child: child,
    );

    final clipped = ClipRRect(borderRadius: BorderRadius.circular(radius), child: content);
    if (onTap == null) return clipped;

    return PressableScale(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: clipped,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.muted),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class AppPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? emoji;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;
  final bool compact;

  const AppPill({
    super.key,
    required this.label,
    this.icon,
    this.emoji,
    this.selected = false,
    this.onTap,
    this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = selected || color != null;
    final background = color ?? (selected ? palette.accent : palette.surfaceAlt);
    final foreground = selected ? palette.accentInk : palette.ink;

    return PressableScale(
      onTap: onTap,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 15,
          vertical: compact ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: active ? background : palette.surfaceAlt.withValues(alpha: palette.isDark ? 0.7 : 0.58),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? palette.accent : palette.line.withValues(alpha: 0.8),
            width: 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[
              Text(emoji!, style: TextStyle(fontSize: compact ? 14 : 16)),
              const SizedBox(width: 7),
            ],
            if (icon != null) ...[
              Icon(icon, size: compact ? 15 : 17, color: active ? foreground : palette.muted),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: compact ? 12 : 13,
                    color: foreground,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class BrandButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expanded;
  final bool secondary;
  final bool small;

  const BrandButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.expanded = true,
    this.secondary = false,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null && !loading;
    final height = small ? 46.0 : 56.0;

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: height,
      padding: EdgeInsets.symmetric(horizontal: small ? 18 : 24),
      decoration: BoxDecoration(
        gradient: secondary
            ? null
            : LinearGradient(
                colors: enabled
                    ? [palette.accent, Color.lerp(palette.accent, Colors.black, 0.16)!]
                    : [palette.surfaceAlt, palette.surfaceAlt],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        color: secondary ? palette.surfaceAlt : null,
        borderRadius: BorderRadius.circular(small ? 15 : 18),
        border: secondary ? Border.all(color: palette.line) : null,
        boxShadow: enabled && !secondary
            ? [
                BoxShadow(
                  color: palette.accent.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: secondary ? palette.ink : palette.accentInk,
              ),
            )
          else if (icon != null) ...[
            Icon(
              icon,
              size: small ? 18 : 20,
              color: secondary ? palette.ink : palette.accentInk,
            ),
            const SizedBox(width: 9),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: secondary ? palette.ink : palette.accentInk,
                  fontSize: small ? 13 : 14,
                ),
          ),
        ],
      ),
    );

    return Opacity(
      opacity: enabled || loading ? 1 : 0.55,
      child: PressableScale(
        onTap: enabled ? onPressed : null,
        child: content,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String? message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accentSoft,
                  border: Border.all(color: palette.line),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 42)),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (message != null) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: 22),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class BrandLoader extends StatefulWidget {
  final String? label;

  const BrandLoader({super.key, this.label});

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(_controller.value);
              return Transform.scale(
                scale: 0.94 + t * 0.08,
                child: Opacity(opacity: 0.55 + t * 0.45, child: child),
              );
            },
            child: const BrandMark(size: 56, animated: false),
          ),
          if (widget.label != null) ...[
            const SizedBox(height: 16),
            Text(
              widget.label!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.muted,
                    letterSpacing: 0.4,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class StaggeredFadeIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset offset;

  const StaggeredFadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.06),
  });

  @override
  State<StaggeredFadeIn> createState() => _StaggeredFadeInState();
}

class _StaggeredFadeInState extends State<StaggeredFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(curve),
        child: widget.child,
      ),
    );
  }
}

class DottedDivider extends StatelessWidget {
  const DottedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _DottedLinePainter(palette.line),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final Color color;

  _DottedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.1, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedLinePainter oldDelegate) => oldDelegate.color != color;
}

class AngleBadge extends StatelessWidget {
  final String text;
  final Color? color;

  const AngleBadge({super.key, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = color ?? palette.butter;
    return Transform.rotate(
      angle: -math.pi / 36,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFF2A1C0A),
                letterSpacing: 1.4,
              ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ClothingVisual {
  final String emoji;
  final IconData icon;
  final List<Color> gradient;

  const ClothingVisual({
    required this.emoji,
    required this.icon,
    required this.gradient,
  });
}

const _visuals = <String, ClothingVisual>{
  'Top': ClothingVisual(
    emoji: '👕',
    icon: Icons.checkroom_rounded,
    gradient: [Color(0xFFF6D0B8), Color(0xFFE6A17E)],
  ),
  'Bottom': ClothingVisual(
    emoji: '👖',
    icon: Icons.dry_cleaning_rounded,
    gradient: [Color(0xFFC6D2E2), Color(0xFF8499B5)],
  ),
  'Shoes': ClothingVisual(
    emoji: '👟',
    icon: Icons.ice_skating_rounded,
    gradient: [Color(0xFFE5D7C3), Color(0xFFB49B79)],
  ),
  'Outerwear': ClothingVisual(
    emoji: '🧥',
    icon: Icons.ac_unit_rounded,
    gradient: [Color(0xFFD8C4B3), Color(0xFF9E8471)],
  ),
  'Accessories': ClothingVisual(
    emoji: '👜',
    icon: Icons.diamond_outlined,
    gradient: [Color(0xFFF0D1DF), Color(0xFFD094B3)],
  ),
  'Dress': ClothingVisual(
    emoji: '👗',
    icon: Icons.woman_2_rounded,
    gradient: [Color(0xFFF3C2B9), Color(0xFFD1837F)],
  ),
  'Sportswear': ClothingVisual(
    emoji: '🎽',
    icon: Icons.directions_run_rounded,
    gradient: [Color(0xFFCBE0CA), Color(0xFF8CAF90)],
  ),
  'Underwear': ClothingVisual(
    emoji: '🩲',
    icon: Icons.favorite_border_rounded,
    gradient: [Color(0xFFEADFD1), Color(0xFFC4AE96)],
  ),
};

ClothingVisual visualForCategory(String category) {
  return _visuals[category] ??
      const ClothingVisual(
        emoji: '✨',
        icon: Icons.auto_awesome_rounded,
        gradient: [Color(0xFFF3D9C8), Color(0xFFD7A98E)],
      );
}

class CategoryArtwork extends StatelessWidget {
  final String category;
  final String? imageUrl;
  final double? height;
  final double radius;
  final BoxFit fit;
  final bool showEmoji;
  final String? heroTag;

  const CategoryArtwork({
    super.key,
    required this.category,
    this.imageUrl,
    this.height,
    this.radius = 24,
    this.fit = BoxFit.cover,
    this.showEmoji = true,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visual = visualForCategory(category);
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    Widget artwork = hasImage
        ? Image.network(
            imageUrl!,
            fit: fit,
            width: double.infinity,
            height: height,
            errorBuilder: (_, __, ___) => _placeholder(context, visual, palette),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return _placeholder(context, visual, palette, loading: true);
            },
          )
        : _placeholder(context, visual, palette);

    if (heroTag != null) {
      artwork = Hero(tag: heroTag!, child: artwork);
    }

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: double.infinity, height: height, child: artwork),
    );
    return content;
  }

  Widget _placeholder(
    BuildContext context,
    ClothingVisual visual,
    AppPalette palette, {
    bool loading = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final centerSize = (side * 0.36).clamp(16.0, 110.0);
        final ghostSize = (side * 0.72).clamp(30.0, 230.0);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: visual.gradient,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -side * 0.08,
                right: -side * 0.04,
                child: Text(
                  visual.emoji,
                  style: TextStyle(
                    fontSize: ghostSize,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
              ),
              Center(
                child: loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : showEmoji
                        ? Text(
                            visual.emoji,
                            style: TextStyle(fontSize: centerSize),
                          )
                        : Icon(
                            visual.icon,
                            color: Colors.white.withValues(alpha: 0.85),
                            size: centerSize * 0.6,
                          ),
              ),
            ],
          ),
        );
      },
    );
  }}

class ColorDot extends StatelessWidget {
  final String colorName;
  final double size;

  const ColorDot({super.key, required this.colorName, this.size = 12});

  static const _colors = {
    'Black': Color(0xFF1A1A1A),
    'White': Color(0xFFF8F4EC),
    'Gray': Color(0xFF9A9A9A),
    'Navy': Color(0xFF22304A),
    'Blue': Color(0xFF3C6EB4),
    'LightBlue': Color(0xFF9DC5E8),
    'Red': Color(0xFFC7352D),
    'Burgundy': Color(0xFF6E1F2B),
    'Pink': Color(0xFFE7A4B8),
    'Orange': Color(0xFFE27A32),
    'Yellow': Color(0xFFE8C54C),
    'Green': Color(0xFF4F7D4E),
    'Olive': Color(0xFF7A7A3F),
    'Brown': Color(0xFF6F4B34),
    'Beige': Color(0xFFD9C7A7),
    'Purple': Color(0xFF76509A),
    'Teal': Color(0xFF2F7F7B),
    'Coral': Color(0xFFE8836F),
    'Gold': Color(0xFFC9A34A),
    'Silver': Color(0xFFC7C7C7),
    'Multicolor': Color(0xFFB07CC6),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _colors[colorName] ?? palette.surfaceAlt,
        shape: BoxShape.circle,
        border: Border.all(color: palette.line, width: 1),
      ),
    );
  }
}

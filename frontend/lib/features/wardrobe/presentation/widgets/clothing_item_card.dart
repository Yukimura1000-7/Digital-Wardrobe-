import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../../domain/entities/clothing_item.dart';

class ClothingItemCard extends StatelessWidget {
  final ClothingItem item;
  final VoidCallback? onTap;

  const ClothingItemCard({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;
    final visual = visualForCategory(item.category);

    return AtelierCard(
      padding: EdgeInsets.zero,
      radius: 26,
      onTap: onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CategoryArtwork(
            category: item.category,
            imageUrl: item.imageUrl,
            heroTag: 'item-${item.id}',
            radius: 0,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.76),
                  ],
                  stops: const [0.32, 0.58, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(visual.emoji, style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 5),
                  Text(
                    enumLabel(item.category, locale),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFF221812),
                          letterSpacing: 0.2,
                          fontSize: 10,
                        ),
                  ),
                ],
              ),
            ),
          ),
          if (item.isFavorite)
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.favorite_rounded, size: 16, color: palette.danger),
              ),
            ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 21,
                        height: 1.08,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    ColorDot(colorName: item.color, size: 9),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        [
                          if (item.brand != null && item.brand!.isNotEmpty) item.brand!,
                          enumLabel(item.color, locale),
                          enumLabel(item.style, locale),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                              letterSpacing: 0.3,
                              fontSize: 10,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../../../../core/ui/score_ring.dart';
import '../../../wardrobe/domain/entities/clothing_item.dart';
import '../../domain/entities/outfit.dart';

class OutfitCard extends StatelessWidget {
  final Outfit outfit;

  const OutfitCard({super.key, required this.outfit});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;
    final visibleItems = outfit.items.take(4).toList();
    final hiddenCount = outfit.items.length - visibleItems.length;

    return AtelierCard(
      padding: const EdgeInsets.all(18),
      radius: 32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ScoreRing(score: outfit.score, size: 58),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.get('theLook', locale).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.muted,
                            letterSpacing: 2,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${outfit.items.length} ${AppStrings.plural(locale, outfit.items.length, AppStrings.get('pieceOne', locale), AppStrings.get('pieceFew', locale), AppStrings.get('pieceMany', locale))}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              if (outfit.weatherInfo != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: palette.line),
                  ),
                  child: Row(
                    children: [
                      const Text('🌤️', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 5),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(
                          outfit.weatherInfo!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                                fontSize: 9,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = visibleItems.length == 1 ? 1 : 2;
                final rows = (visibleItems.length / columns).ceil();
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: columns == 1
                        ? constraints.maxWidth / constraints.maxHeight
                        : (constraints.maxWidth / 2) / ((constraints.maxHeight - (rows - 1) * 10) / rows),
                  ),
                  itemCount: visibleItems.length,
                  itemBuilder: (context, index) {
                    final item = visibleItems[index];
                    return _OutfitTile(
                      item: item,
                      locale: locale,
                      hiddenCount: index == visibleItems.length - 1 ? hiddenCount : 0,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OutfitTile extends StatelessWidget {
  final ClothingItem item;
  final String locale;
  final int hiddenCount;

  const _OutfitTile({required this.item, required this.locale, this.hiddenCount = 0});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visual = visualForCategory(item.category);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CategoryArtwork(
            category: item.category,
            imageUrl: item.imageUrl,
            radius: 0,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.66),
                  ],
                  stops: const [0.35, 0.62, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Text(visual.emoji, style: const TextStyle(fontSize: 18)),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                ),
                Text(
                  '${enumLabel(item.color, locale)} · ${enumLabel(item.style, locale)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 8,
                      ),
                ),
              ],
            ),
          ),
          if (hiddenCount > 0)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '+$hiddenCount',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.accentInk,
                        fontSize: 9,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../../../../core/ui/score_ring.dart';
import '../../domain/entities/outfit.dart';
import '../bloc/outfit_history_bloc.dart';

class OutfitHistoryPage extends StatelessWidget {
  const OutfitHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;

    return BlocProvider(
      create: (_) => getIt<OutfitHistoryBloc>()..add(const OutfitHistoryFirstPageRequested()),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: PageFrame(
            maxWidth: 1040,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 8),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.canPop() ? context.pop() : context.go('/outfits'),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.get('outfitHistory', locale).toUpperCase(),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: palette.accent,
                                    letterSpacing: 2.2,
                                  ),
                            ),
                            Text(
                              AppStrings.get('yourLooks', locale),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: BlocBuilder<OutfitHistoryBloc, OutfitHistoryState>(
                    builder: (context, state) {
                      if (state is OutfitHistoryLoading || state is OutfitHistoryInitial) {
                        return BrandLoader(label: AppStrings.get('loadingLooks', locale));
                      }

                      if (state is OutfitHistoryError) {
                        return EmptyState(
                          emoji: '🧵',
                          title: AppStrings.get('somethingWentWrong', locale),
                          message: state.message,
                          action: BrandButton(
                            label: AppStrings.get('retry', locale),
                            icon: Icons.refresh_rounded,
                            expanded: false,
                            small: true,
                            onPressed: () => context
                                .read<OutfitHistoryBloc>()
                                .add(const OutfitHistoryFirstPageRequested()),
                          ),
                        );
                      }

                      if (state is OutfitHistoryLoaded) {
                        if (state.outfits.isEmpty) {
                          return EmptyState(
                            emoji: '🗂️',
                            title: AppStrings.get('historyEmpty', locale),
                            message: AppStrings.get('historyEmptyHint', locale),
                            action: BrandButton(
                              label: AppStrings.get('outfitRecommendations', locale),
                              icon: Icons.auto_awesome_rounded,
                              expanded: false,
                              small: true,
                              onPressed: () => context.go('/outfits'),
                            ),
                          );
                        }

                        return RefreshIndicator(
                          color: palette.accent,
                          backgroundColor: palette.surface,
                          onRefresh: () async {
                            context
                                .read<OutfitHistoryBloc>()
                                .add(const OutfitHistoryRefreshed());
                          },
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (notification) {
                              if (notification.metrics.pixels >=
                                  notification.metrics.maxScrollExtent - 260) {
                                context
                                    .read<OutfitHistoryBloc>()
                                    .add(const OutfitHistoryNextPageRequested());
                              }
                              return false;
                            },
                            child: ListView.separated(
                              padding: const EdgeInsets.only(top: 10, bottom: 120),
                              itemCount: state.outfits.length + (state.isLoadingMore ? 1 : 0),
                              separatorBuilder: (_, __) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                if (index >= state.outfits.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 20),
                                    child: Center(child: BrandLoader()),
                                  );
                                }
                                return _HistoryCard(
                                  outfit: state.outfits[index],
                                  locale: locale,
                                  index: state.outfits.length - index,
                                );
                              },
                            ),
                          ),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Outfit outfit;
  final String locale;
  final int index;

  const _HistoryCard({required this.outfit, required this.locale, required this.index});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final date = outfit.wornAt ?? outfit.createdAt;
    final items = outfit.items;
    final visual = items.isNotEmpty ? visualForCategory(items.first.category) : null;

    return AtelierCard(
      padding: const EdgeInsets.all(18),
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat.MMM(locale == 'ru' ? 'ru_RU' : 'en_US').format(date).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.accent,
                            fontSize: 9,
                          ),
                    ),
                    Text(
                      DateFormat.d().format(date),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      outfit.name ?? AppStrings.get('lookNumber', locale).replaceAll('{number}', '$index'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat.yMMMEd(locale == 'ru' ? 'ru_RU' : 'en_US').format(date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                    ),
                  ],
                ),
              ),
              ScoreRing(score: outfit.score, size: 48),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (visual != null) Text(visual.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  items.map((e) => e.name).take(3).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                ),
              ),
              if (outfit.weatherInfo != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    outfit.weatherInfo!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items.take(6))
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.line),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CategoryArtwork(
                    category: item.category,
                    imageUrl: item.imageUrl,
                    radius: 11,
                  ),
                ),
              if (items.length > 6)
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '+${items.length - 6}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.accent,
                          fontSize: 10,
                        ),
                  ),
                ),
              if (outfit.isLiked == true)
                AppPill(
                  label: AppStrings.get('liked', locale),
                  emoji: '💚',
                  compact: true,
                ),
              if (outfit.isDisliked == true)
                AppPill(
                  label: AppStrings.get('disliked', locale),
                  emoji: '🙅',
                  compact: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/brand.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../bloc/wardrobe_bloc.dart';
import '../widgets/clothing_item_card.dart';

class WardrobePage extends StatefulWidget {
  const WardrobePage({super.key});

  @override
  State<WardrobePage> createState() => _WardrobePageState();
}

class _WardrobePageState extends State<WardrobePage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  static const _categories = [
    (null, 'catAll', '✨'),
    ('Top', 'catTop', '👕'),
    ('Bottom', 'catBottom', '👖'),
    ('Shoes', 'catShoes', '👟'),
    ('Outerwear', 'catOuterwear', '🧥'),
    ('Accessories', 'catAccessory', '👜'),
    ('Dress', 'catDress', '👗'),
  ];

  static const Object _unchanged = Object();

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  WardrobeLoadRequested _requestFor(
    BuildContext context, {
    Object? category = _unchanged,
    Object? season = _unchanged,
    Object? searchTerm = _unchanged,
  }) {
    final current = context.read<WardrobeBloc>().state;
    final loaded = current is WardrobeLoaded ? current : null;

    return WardrobeLoadRequested(
      category: identical(category, _unchanged) ? loaded?.activeCategory : category as String?,
      season: identical(season, _unchanged) ? loaded?.activeSeason : season as String?,
      searchTerm:
          identical(searchTerm, _unchanged) ? loaded?.activeSearchTerm : searchTerm as String?,
    );
  }

  void _triggerSearch(BuildContext context) {
    final raw = _searchController.text.trim();
    context.read<WardrobeBloc>().add(
          _requestFor(context, searchTerm: raw.isEmpty ? null : raw),
        );
  }

  void _reload(BuildContext context) {
    context.read<WardrobeBloc>().add(_requestFor(context));
  }

  Future<void> _openItem(BuildContext context, String itemId) async {
    final bloc = context.read<WardrobeBloc>();
    await context.push('/wardrobe/$itemId');
    if (!context.mounted) return;
    bloc.add(_requestFor(context));
  }

  Future<void> _openAddItem(BuildContext context) async {
    final bloc = context.read<WardrobeBloc>();
    await context.push('/wardrobe/add');
    if (!context.mounted) return;
    bloc.add(_requestFor(context));
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;

    return BlocProvider(
      create: (_) => getIt<WardrobeBloc>()..add(const WardrobeLoadRequested()),
      child: Builder(
        builder: (blocContext) => Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: MediaQuery.sizeOf(context).width >= 980
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: PressableScale(
                    onTap: () => _openAddItem(blocContext),
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [palette.accent, Color.lerp(palette.accent, Colors.black, 0.2)!],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: palette.accent.withValues(alpha: 0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(Icons.add_rounded, color: palette.accentInk, size: 28),
                    ),
                  ),
                ),
          body: SafeArea(
            bottom: false,
            child: PageFrame(
              child: BlocBuilder<WardrobeBloc, WardrobeState>(
                builder: (context, state) {
                  final loaded = state is WardrobeLoaded ? state : null;
                  return RefreshIndicator(
                    color: palette.accent,
                    backgroundColor: palette.surface,
                    onRefresh: () async {
                      _reload(blocContext);
                    },
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification.metrics.pixels >=
                            notification.metrics.maxScrollExtent - 360) {
                          context.read<WardrobeBloc>().add(const WardrobeLoadMoreRequested());
                        }
                        return false;
                      },
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 20, 0, 0),
                              child: _TopBar(
                                locale: locale,
                                onAdd: () => _openAddItem(blocContext),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: StaggeredFadeIn(
                                child: _HeroCard(
                                  locale: locale,
                                  totalCount: loaded?.totalCount ?? 0,
                                  categories: loaded?.items.map((e) => e.category).toSet().length ?? 0,
                                ),
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: _SearchRow(
                                locale: locale,
                                controller: _searchController,
                                onChanged: (_) {
                                  setState(() {});
                                  _searchDebounce?.cancel();
                                  _searchDebounce = Timer(
                                    const Duration(milliseconds: 320),
                                    () => _triggerSearch(blocContext),
                                  );
                                },
                                onSubmitted: (_) => _triggerSearch(blocContext),
                                onClear: () {
                                  _searchController.clear();
                                  _triggerSearch(blocContext);
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16, bottom: 10),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (var i = 0; i < _categories.length; i++) ...[
                                      Builder(
                                        builder: (context) {
                                          final (value, key, emoji) = _categories[i];
                                          final active = loaded?.activeCategory == value;
                                          return AppPill(
                                            label: AppStrings.get(key, locale),
                                            emoji: emoji,
                                            selected: active,
                                            onTap: () {
                                              final raw = _searchController.text.trim();
                                              blocContext.read<WardrobeBloc>().add(
                                                    _requestFor(
                                                      blocContext,
                                                      category: value,
                                                      searchTerm: raw.isEmpty ? null : raw,
                                                    ),
                                                  );
                                            },
                                          );
                                        },
                                      ),
                                      if (i != _categories.length - 1) const SizedBox(width: 9),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (state is WardrobeLoading)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: BrandLoader(
                                label: AppStrings.get('openingCloset', locale),
                              ),
                            )
                          else if (state is WardrobeError)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyState(
                                emoji: '🧺',
                                title: AppStrings.get('somethingWentWrong', locale),
                                message: state.message,
                                action: BrandButton(
                                  label: AppStrings.get('retry', locale),
                                  icon: Icons.refresh_rounded,
                                  expanded: false,
                                  small: true,
                                  onPressed: () => _reload(blocContext),
                                ),
                              ),
                            )
                          else if (loaded != null && loaded.items.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: EmptyState(
                                emoji: (loaded.activeSearchTerm ?? '').isNotEmpty ||
                                        loaded.activeCategory != null
                                    ? '🔎'
                                    : '🪝',
                                title: (loaded.activeSearchTerm ?? '').isNotEmpty ||
                                        loaded.activeCategory != null
                                    ? AppStrings.get('noResults', locale)
                                    : AppStrings.get('wardrobeEmpty', locale),
                                message: (loaded.activeSearchTerm ?? '').isNotEmpty ||
                                        loaded.activeCategory != null
                                    ? AppStrings.get('noResultsHint', locale)
                                    : AppStrings.get('wardrobeAddFirst', locale),
                                action: BrandButton(
                                  label: AppStrings.get('addItem', locale),
                                  icon: Icons.add_rounded,
                                  expanded: false,
                                  small: true,
                                  onPressed: () => _openAddItem(blocContext),
                                ),
                              ),
                            )
                          else if (loaded != null) ...[
                            SliverToBoxAdapter(
                              child: SectionHeader(
                                title: AppStrings.get('yourPieces', locale),
                                subtitle: AppStrings.get('piecesCount', locale)
                                    .replaceAll('{count}', '${loaded.totalCount}'),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.only(top: 16, bottom: 120),
                              sliver: SliverLayoutBuilder(
                                builder: (context, constraints) {
                                  final width = constraints.crossAxisExtent;
                                  final columns = width >= 1080
                                      ? 4
                                      : width >= 760
                                          ? 3
                                          : 2;
                                  return SliverGrid(
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: 16,
                                      crossAxisSpacing: 16,
                                      childAspectRatio: 0.73,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        if (index >= loaded.items.length) {
                                          return const Center(child: BrandLoader());
                                        }
                                        final item = loaded.items[index];
                                        return StaggeredFadeIn(
                                          key: ValueKey(item.id),
                                          delay: Duration(milliseconds: (index % 8) * 38),
                                          offset: const Offset(0, 0.035),
                                          child: ClothingItemCard(
                                            item: item,
                                            onTap: () => _openItem(blocContext, item.id),
                                          ),
                                        );
                                      },
                                      childCount:
                                          loaded.items.length + (loaded.isLoadingMore ? 1 : 0),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String locale;
  final VoidCallback onAdd;

  const _TopBar({required this.locale, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final wide = MediaQuery.sizeOf(context).width >= 980;

    return Row(
      children: [
        if (!wide) ...[
          const BrandLogo(markSize: 40, showWordmark: false),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('myWardrobe', locale),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  AppStrings.get('curatedForYou', locale),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
        ] else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('myWardrobe', locale),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  AppStrings.get('curatedForYou', locale),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
        if (wide)
          BrandButton(
            label: AppStrings.get('addPiece', locale),
            icon: Icons.add_rounded,
            expanded: false,
            small: true,
            onPressed: onAdd,
          ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String locale;
  final int totalCount;
  final int categories;

  const _HeroCard({
    required this.locale,
    required this.totalCount,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 26),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.heroGradient,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.22),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -60,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 620;
              final copy = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    ),
                    child: Text(
                      AppStrings.get('yourCloset', locale).toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                            letterSpacing: 1.8,
                          ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppStrings.get('wardrobeHeroTitle', locale),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontSize: wide ? 42 : 34,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.get('wardrobeHeroSubtitle', locale),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.76),
                          height: 1.5,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      _HeroStat(value: '$totalCount', label: AppStrings.plural(locale, totalCount, AppStrings.get('pieceOne', locale), AppStrings.get('pieceFew', locale), AppStrings.get('pieceMany', locale))),
                      _HeroStat(value: '$categories', label: AppStrings.plural(locale, categories, AppStrings.get('categoryOne', locale), AppStrings.get('categoryFew', locale), AppStrings.get('categoryMany', locale))),
                      _HeroStat(value: '24/7', label: AppStrings.get('styling', locale)),
                    ],
                  ),
                ],
              );

              if (!wide) return copy;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: copy),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 4,
                    child: _HeroArt(locale: locale),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.68),
                  letterSpacing: 0.4,
                ),
          ),
        ],
      ),
    );
  }
}

class _HeroArt extends StatelessWidget {
  final String locale;

  const _HeroArt({required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final cards = [
      (visualForCategory('Dress'), -0.09, 0.0),
      (visualForCategory('Shoes'), 0.08, 18.0),
      (visualForCategory('Accessories'), -0.03, 48.0),
    ];

    return SizedBox(
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < cards.length; i++)
            Positioned(
              left: 34.0 + i * 62,
              top: cards[i].$3,
              child: Transform.rotate(
                angle: cards[i].$2,
                child: Container(
                  width: 116,
                  height: 150,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: palette.line),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 22,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: cards[i].$1.gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                cards[i].$1.emoji,
                                style: const TextStyle(fontSize: 42),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(9),
                        child: Text(
                          'ATELIER',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 8,
                                letterSpacing: 1.2,
                                color: palette.muted,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            top: 4,
            right: 0,
            child: Transform.rotate(
              angle: 0.22,
              child: AngleBadge(text: AppStrings.get('newSeason', locale)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  final String locale;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _SearchRow({
    required this.locale,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.line),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: palette.isDark ? 0.2 : 0.035),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: AppStrings.get('searchHint', locale),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: onClear,
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../weather/presentation/cubit/weather_cubit.dart';
import '../../../weather/presentation/widgets/weather_card.dart';
import '../bloc/recommendation_bloc.dart';
import '../widgets/mood_selector.dart';
import '../widgets/outfit_card.dart';

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  String? _city;
  late final WeatherCubit _weatherCubit;

  @override
  void initState() {
    super.initState();
    _weatherCubit = getIt<WeatherCubit>();
    _loadCity();
  }

  @override
  void dispose() {
    _weatherCubit.close();
    super.dispose();
  }

  Future<void> _loadCity() async {
    try {
      final profile = await getIt<ProfileRepository>().getProfile();
      if (!mounted) return;
      setState(() => _city = profile.city);
      if (_city != null && _city!.isNotEmpty) {
        await _weatherCubit.loadWeather(_city!);
      }
    } catch (_) {
      // The edit works without a city; weather is simply omitted.
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    return BlocProvider(
      create: (_) => getIt<RecommendationBloc>(),
      child: Builder(
        builder: (blocContext) => Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 1040;
                return PageFrame(
                  maxWidth: 1240,
                  child: BlocBuilder<RecommendationBloc, RecommendationState>(
                    builder: (context, state) {
                      final controls = _Controls(
                        locale: locale,
                        city: _city,
                        weatherCubit: _weatherCubit,
                        state: state,
                        showNote: wide,
                        onGenerate: () => blocContext
                            .read<RecommendationBloc>()
                            .add(const RecommendationRequested()),
                      );

                      if (wide) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Header(locale: locale),
                              const SizedBox(height: 18),
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 340,
                                      child: SingleChildScrollView(child: controls),
                                    ),
                                    const SizedBox(width: 22),
                                    Expanded(
                                      child: _StateView(
                                        locale: locale,
                                        state: state,
                                        onGenerate: () => blocContext
                                            .read<RecommendationBloc>()
                                            .add(const RecommendationRequested()),
                                        onLike: (id) => blocContext
                                            .read<RecommendationBloc>()
                                            .add(OutfitLiked(id)),
                                        onDislike: (id) => blocContext
                                            .read<RecommendationBloc>()
                                            .add(OutfitDisliked(id)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(0, 20, 0, 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(locale: locale),
                            const SizedBox(height: 18),
                            controls,
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 560,
                              child: _StateView(
                                locale: locale,
                                state: state,
                                onGenerate: () => blocContext
                                    .read<RecommendationBloc>()
                                    .add(const RecommendationRequested()),
                                onLike: (id) => blocContext
                                    .read<RecommendationBloc>()
                                    .add(OutfitLiked(id)),
                                onDislike: (id) => blocContext
                                    .read<RecommendationBloc>()
                                    .add(OutfitDisliked(id)),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String locale;

  const _Header({required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.get('dailyEdit', locale).toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.accent,
                      letterSpacing: 2.4,
                    ),
              ),
              const SizedBox(height: 5),
              Text(
                AppStrings.get('outfitRecommendations', locale),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.get('recommendationsSubtitle', locale),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
        AppPill(
          label: AppStrings.get('outfitHistory', locale),
          icon: Icons.history_rounded,
          onTap: () => context.go('/outfits/history'),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  final String locale;
  final String? city;
  final WeatherCubit weatherCubit;
  final RecommendationState state;
  final bool showNote;
  final VoidCallback onGenerate;

  const _Controls({
    required this.locale,
    required this.city,
    required this.weatherCubit,
    required this.state,
    required this.showNote,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final loaded = state is RecommendationLoaded ? state as RecommendationLoaded : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (city != null && city!.isNotEmpty) ...[
          BlocProvider.value(
            value: weatherCubit,
            child: const WeatherCard(),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          AppStrings.get('pickYourMood', locale).toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: palette.muted,
                letterSpacing: 1.8,
              ),
        ),
        const SizedBox(height: 10),
        const MoodSelector(),
        const SizedBox(height: 18),
        BrandButton(
          label: state is RecommendationLoading
              ? AppStrings.get('stylingLooks', locale)
              : AppStrings.get('generateOutfits', locale),
          icon: Icons.auto_awesome_rounded,
          loading: state is RecommendationLoading,
          onPressed: state is RecommendationLoading ? null : onGenerate,
        ),
        if (showNote) ...[
          const SizedBox(height: 18),
          _StylistNote(
            locale: locale,
            weatherInfo: loaded?.outfits.isNotEmpty == true
                ? loaded!.outfits[loaded.currentIndex].weatherInfo
                : null,
          ),
        ],
      ],
    );
  }
}

class _StylistNote extends StatelessWidget {
  final String locale;
  final String? weatherInfo;

  const _StylistNote({required this.locale, this.weatherInfo});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = weatherInfo != null && weatherInfo!.isNotEmpty
        ? (locale == 'ru'
            ? 'Сегодня в $weatherInfo. Слои и комфортные ткани — беспроигрышный ход.'
            : 'Today in $weatherInfo. Layers and comfortable fabrics are a safe bet.')
        : AppStrings.get('stylistHintDefault', locale);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.accentSoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💡', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                AppStrings.get('stylistHintTitle', locale),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.muted,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _StateView extends StatelessWidget {
  final String locale;
  final RecommendationState state;
  final VoidCallback onGenerate;
  final ValueChanged<String> onLike;
  final ValueChanged<String> onDislike;

  const _StateView({
    required this.locale,
    required this.state,
    required this.onGenerate,
    required this.onLike,
    required this.onDislike,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (state is RecommendationLoading) {
      return BrandLoader(label: AppStrings.get('stylingLooks', locale));
    }

    if (state is RecommendationError) {
      final error = state as RecommendationError;
      return EmptyState(
        emoji: '🧵',
        title: AppStrings.get('somethingWentWrong', locale),
        message: error.message,
        action: BrandButton(
          label: AppStrings.get('retry', locale),
          icon: Icons.refresh_rounded,
          expanded: false,
          small: true,
          onPressed: onGenerate,
        ),
      );
    }

    if (state is RecommendationEmpty) {
      return EmptyState(
        emoji: '🪄',
        title: AppStrings.get('noMoreOutfits', locale),
        message: AppStrings.get('addMoreItems', locale),
        action: BrandButton(
          label: AppStrings.get('generateOutfits', locale),
          icon: Icons.auto_awesome_rounded,
          expanded: false,
          small: true,
          onPressed: onGenerate,
        ),
      );
    }

    if (state is RecommendationLoaded) {
      final loaded = state as RecommendationLoaded;
      final outfit = loaded.outfits[loaded.currentIndex];

      return Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final offset = Tween<Offset>(
                  begin: const Offset(0.04, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: offset, child: child),
                );
              },
              child: OutfitCard(key: ValueKey(outfit.id), outfit: outfit),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionCircle(
                emoji: '🙅',
                label: AppStrings.get('disliked', locale),
                color: palette.danger,
                onTap: () => onDislike(outfit.id),
              ),
              const SizedBox(width: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.line),
                ),
                child: Text(
                  '${loaded.currentIndex + 1} / ${loaded.outfits.length}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              const SizedBox(width: 22),
              _ActionCircle(
                emoji: '💚',
                label: AppStrings.get('liked', locale),
                color: palette.sage,
                onTap: () => onLike(outfit.id),
              ),
            ],
          ),
        ],
      );
    }

    return EmptyState(
      emoji: '🪄',
      title: AppStrings.get('selectMoodHint', locale),
      message: AppStrings.get('recommendationEmptyHint', locale),
      action: BrandButton(
        label: AppStrings.get('generateOutfits', locale),
        icon: Icons.auto_awesome_rounded,
        expanded: false,
        small: true,
        onPressed: onGenerate,
      ),
    );
  }
}

class _ActionCircle extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCircle({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        width: 66,
        height: 66,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 1),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontSize: 8,
                    letterSpacing: 0.2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

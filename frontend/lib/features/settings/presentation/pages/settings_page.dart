import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/brand.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final theme = context.watch<ThemeCubit>().state;
    final palette = context.palette;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(AppStrings.get('settingsTitle', locale)),
      ),
      body: SafeArea(
        top: false,
        child: PageFrame(
          maxWidth: 980,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 60),
            children: [
              StaggeredFadeIn(
                child: AtelierCard(
                  padding: const EdgeInsets.all(24),
                  gradient: LinearGradient(
                    colors: palette.heroGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Row(
                    children: [
                      const Text('🎨', style: TextStyle(fontSize: 32)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.get('makeItFeelLikeYou', locale),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.get('makeItFeelLikeYouHint', locale),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: AppStrings.get('appearance', locale),
                subtitle: AppStrings.get('appearanceHint', locale),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 760 ? 3 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AppThemeType.values.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.45,
                    ),
                    itemBuilder: (context, index) {
                      final type = AppThemeType.values[index];
                      return _ThemeCard(
                        type: type,
                        selected: type == theme,
                        locale: locale,
                        onTap: () => context.read<ThemeCubit>().setTheme(type),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 26),
              SectionHeader(
                title: AppStrings.get('language', locale),
                subtitle: AppStrings.get('languageHint', locale),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _LanguageCard(
                      code: 'ru',
                      title: AppStrings.get('russian', locale),
                      emoji: '🇷🇺',
                      selected: locale == 'ru',
                      onTap: () => context.read<LocaleCubit>().setLocale('ru'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LanguageCard(
                      code: 'en',
                      title: AppStrings.get('english', locale),
                      emoji: '🇬🇧',
                      selected: locale == 'en',
                      onTap: () => context.read<LocaleCubit>().setLocale('en'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              AtelierCard(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    const BrandLogo(markSize: 48, showWordmark: false),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ATELIER', style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 3),
                          Text(
                            AppStrings.get('aboutHint', locale),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: palette.muted,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'v1.0',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.muted,
                            letterSpacing: 1.2,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final AppThemeType type;
  final bool selected;
  final String locale;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.type,
    required this.selected,
    required this.locale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final preview = AppTheme.paletteOf(type);
    final nameKey = 'theme${type.name[0].toUpperCase()}${type.name.substring(1)}';

    return PressableScale(
      onTap: onTap,
      scale: 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: preview.background,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? palette.accent : preview.line,
            width: selected ? 2.4 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Swatch(color: preview.surface, border: preview.line),
                _Swatch(color: preview.accent),
                _Swatch(color: preview.sage),
                const Spacer(),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 19, color: palette.accent),
              ],
            ),
            const Spacer(),
            Text(
              AppStrings.get(nameKey, locale),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: preview.ink,
                  ),
            ),
            Text(
              type == AppThemeType.dark ||
                      type == AppThemeType.ocean ||
                      type == AppThemeType.forest
                  ? 'DARK'
                  : 'LIGHT',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: preview.muted,
                    fontSize: 8,
                    letterSpacing: 1.2,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  final Color? border;

  const _Swatch({required this.color, this.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: border ?? Colors.black.withValues(alpha: 0.08)),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String code;
  final String title;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageCard({
    required this.code,
    required this.title,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? palette.accent : palette.line),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 20, color: palette.accent),
          ],
        ),
      ),
    );
  }
}

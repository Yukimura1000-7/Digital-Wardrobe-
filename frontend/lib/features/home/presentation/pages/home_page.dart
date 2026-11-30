import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/brand.dart';

class HomePage extends StatelessWidget {
  final Widget child;

  const HomePage({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/outfits')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  void _go(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/wardrobe');
        break;
      case 1:
        context.go('/outfits');
        break;
      case 2:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;
    final index = _currentIndex(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        final content = SoftBackdrop(child: child);

        if (wide) {
          return Scaffold(
            backgroundColor: palette.background,
            body: SoftBackdrop(
              child: Row(
                children: [
                  _SideRail(
                    selectedIndex: index,
                    locale: locale,
                    onSelected: (i) => _go(context, i),
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: palette.background,
          body: content,
          bottomNavigationBar: _FloatingNav(
            selectedIndex: index,
            locale: locale,
            onSelected: (i) => _go(context, i),
          ),
        );
      },
    );
  }
}

class _SideRail extends StatelessWidget {
  final int selectedIndex;
  final String locale;
  final ValueChanged<int> onSelected;

  const _SideRail({
    required this.selectedIndex,
    required this.locale,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = [
      (Icons.checkroom_rounded, 'navWardrobe'),
      (Icons.auto_awesome_rounded, 'navOutfits'),
      (Icons.face_retouching_natural_rounded, 'navProfile'),
    ];

    return Container(
      width: 264,
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.94),
        border: Border(right: BorderSide(color: palette.line.withValues(alpha: 0.7))),
      ),
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandLogo(markSize: 48),
              const SizedBox(height: 38),
              Text(
                AppStrings.get('navWardrobe', locale).toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.muted,
                      letterSpacing: 2.2,
                    ),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < items.length; i++) ...[
                _RailItem(
                  icon: items[i].$1,
                  label: AppStrings.get(items[i].$2, locale),
                  selected: selectedIndex == i,
                  onTap: () => onSelected(i),
                ),
                const SizedBox(height: 6),
              ],
              const Spacer(),
              _RailCard(
                title: AppStrings.get('railTipTitle', locale),
                body: AppStrings.get('railTipBody', locale),
                icon: Icons.lightbulb_outline_rounded,
              ),
              const SizedBox(height: 16),
              _RailItem(
                icon: Icons.tune_rounded,
                label: AppStrings.get('settings', locale),
                selected: false,
                onTap: () => context.go('/profile/settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 21,
              color: selected ? palette.accent : palette.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? palette.ink : palette.muted,
                    ),
              ),
            ),
            if (selected)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: palette.accent, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }
}

class _RailCard extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;

  const _RailCard({required this.title, required this.body, required this.icon});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.accent, Color.lerp(palette.accent, Colors.black, 0.18)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: palette.accentInk, size: 20),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: palette.accentInk),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.accentInk.withValues(alpha: 0.78),
                ),
          ),
        ],
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  final int selectedIndex;
  final String locale;
  final ValueChanged<int> onSelected;

  const _FloatingNav({
    required this.selectedIndex,
    required this.locale,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = [
      (Icons.checkroom_rounded, 'navWardrobe'),
      (Icons.auto_awesome_rounded, 'navOutfits'),
      (Icons.face_retouching_natural_rounded, 'navProfile'),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surface.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: palette.line.withValues(alpha: 0.9)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: palette.isDark ? 0.35 : 0.09),
                    blurRadius: 26,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: PressableScale(
                        onTap: () => onSelected(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: selectedIndex == i ? palette.accentSoft : Colors.transparent,
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                items[i].$1,
                                size: 21,
                                color: selectedIndex == i ? palette.accent : palette.muted,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  AppStrings.get(items[i].$2, locale),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        fontSize: 12,
                                        color: selectedIndex == i ? palette.ink : palette.muted,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

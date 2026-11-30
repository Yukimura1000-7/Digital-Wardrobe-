import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../bloc/recommendation_bloc.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({super.key});

  static const moods = [
    ('moodEnergetic', '⚡', 'Energetic'),
    ('moodRelaxed', '🌿', 'Relaxed'),
    ('moodConfident', '✨', 'Confident'),
    ('moodCreative', '🎨', 'Creative'),
    ('moodProfessional', '💼', 'Professional'),
    ('moodRomantic', '🌹', 'Romantic'),
    ('moodAdventurous', '🧭', 'Adventurous'),
    ('moodCozy', '☕', 'Cozy'),
  ];

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final state = context.watch<RecommendationBloc>().state;
    final activeMood = state is RecommendationLoaded ? state.mood : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        // A wrapping grid keeps every mood card fully visible. The previous
        // horizontal list clipped the third card on the 340px control column.
        final columns = constraints.maxWidth >= 520 ? 4 : 3;
        final gap = 9.0;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (locKey, emoji, apiValue) in moods)
              _MoodCard(
                width: width,
                emoji: emoji,
                label: AppStrings.get(locKey, locale),
                selected: activeMood == apiValue,
                onTap: () => context.read<RecommendationBloc>().add(
                      RecommendationRequested(mood: apiValue),
                    ),
              ),
          ],
        );
      },
    );
  }
}

class _MoodCard extends StatelessWidget {
  final double width;
  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MoodCard({
    required this.width,
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: width,
      height: 88,
      child: PressableScale(
        onTap: onTap,
        scale: 0.95,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: [palette.accent, Color.lerp(palette.accent, Colors.black, 0.2)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: selected ? null : palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? palette.accent : palette.line),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected ? palette.accentInk : palette.ink,
                      letterSpacing: 0.1,
                      fontSize: 9,
                      height: 1.15,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

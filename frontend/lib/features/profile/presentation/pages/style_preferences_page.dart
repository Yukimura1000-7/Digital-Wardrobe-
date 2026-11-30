import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/clothing_visuals.dart';
import '../bloc/profile_bloc.dart';

class StylePreferencesPage extends StatefulWidget {
  const StylePreferencesPage({super.key});

  @override
  State<StylePreferencesPage> createState() => _StylePreferencesPageState();
}

class _StylePreferencesPageState extends State<StylePreferencesPage> {
  final Set<String> _selectedStyles = {};
  final Set<String> _selectedColors = {};
  String _defaultMood = 'Relaxed';
  bool _preferComfort = false;
  bool _avoidRepetition = true;

  static const styles = [
    ('Casual', 'stylCasual', '🙂'),
    ('Formal', 'stylFormal', '🕴️'),
    ('Business', 'stylBusiness', '💼'),
    ('Sporty', 'stylSporty', '🏃'),
    ('Streetwear', 'stylStreetwear', '🛹'),
    ('Bohemian', 'stylBohemian', '🌾'),
    ('Classic', 'stylClassic', '🎩'),
    ('Minimalist', 'stylMinimalist', '◻️'),
    ('Romantic', 'stylRomantic', '🌹'),
    ('Grunge', 'stylGrunge', '🎸'),
  ];

  static const colors = [
    ('Black', 'colBlack'),
    ('White', 'colWhite'),
    ('Gray', 'colGray'),
    ('Navy', 'colNavy'),
    ('Blue', 'colBlue'),
    ('LightBlue', 'colLightBlue'),
    ('Red', 'colRed'),
    ('Burgundy', 'colBurgundy'),
    ('Pink', 'colPink'),
    ('Orange', 'colOrange'),
    ('Yellow', 'colYellow'),
    ('Green', 'colGreen'),
    ('Olive', 'colOlive'),
    ('Brown', 'colBrown'),
    ('Beige', 'colBeige'),
    ('Purple', 'colPurple'),
    ('Teal', 'colTeal'),
    ('Coral', 'colCoral'),
    ('Gold', 'colGold'),
    ('Silver', 'colSilver'),
    ('Multicolor', 'colMulticolor'),
  ];

  static const moods = [
    ('Energetic', 'moodEnergetic', '⚡'),
    ('Relaxed', 'moodRelaxed', '🌿'),
    ('Confident', 'moodConfident', '✨'),
    ('Creative', 'moodCreative', '🎨'),
    ('Professional', 'moodProfessional', '💼'),
    ('Romantic', 'moodRomantic', '🌹'),
    ('Adventurous', 'moodAdventurous', '🧭'),
    ('Cozy', 'moodCozy', '☕'),
  ];

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    final palette = context.palette;

    return BlocProvider(
      create: (_) => getIt<ProfileBloc>()..add(ProfileLoadRequested()),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(AppStrings.get('stylePreferences', locale)),
        ),
        body: SafeArea(
          top: false,
          child: PageFrame(
            maxWidth: 980,
            child: BlocConsumer<ProfileBloc, ProfileState>(
              listener: (context, state) {
                if (state is ProfileLoaded && state.profile.styleProfile != null) {
                  setState(() {
                    _selectedStyles.addAll(state.profile.styleProfile!.preferredStyles);
                    _selectedColors.addAll(state.profile.styleProfile!.preferredColors);
                    _defaultMood = state.profile.styleProfile!.defaultMood;
                    _preferComfort = state.profile.styleProfile!.preferComfort;
                    _avoidRepetition = state.profile.styleProfile!.avoidRepetition;
                  });
                } else if (state is ProfileUpdateSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.get('preferencesSaved', locale))),
                  );
                  if (context.canPop()) context.pop();
                } else if (state is ProfileError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                }
              },
              builder: (context, state) {
                final canSave = state is ProfileLoaded;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StaggeredFadeIn(
                        child: AtelierCard(
                          gradient: LinearGradient(
                            colors: [palette.sage, Color.lerp(palette.sage, Colors.black, 0.2)!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            children: [
                              const Text('🎛️', style: TextStyle(fontSize: 32)),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.get('tuneYourTaste', locale),
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppStrings.get('tuneYourTasteHint', locale),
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
                      const SizedBox(height: 18),
                      AtelierCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SectionHeader(
                              title: AppStrings.get('preferredStyles', locale),
                              subtitle: AppStrings.get('preferredStylesHint', locale),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final (value, key, emoji) in styles)
                                  AppPill(
                                    label: AppStrings.get(key, locale),
                                    emoji: emoji,
                                    selected: _selectedStyles.contains(value),
                                    onTap: () => setState(() {
                                      if (!_selectedStyles.add(value)) {
                                        _selectedStyles.remove(value);
                                      }
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SectionHeader(
                              title: AppStrings.get('preferredColors', locale),
                              subtitle: AppStrings.get('preferredColorsHint', locale),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final (value, key) in colors)
                                  _ColorPill(
                                    label: AppStrings.get(key, locale),
                                    colorName: value,
                                    selected: _selectedColors.contains(value),
                                    onTap: () => setState(() {
                                      if (!_selectedColors.add(value)) {
                                        _selectedColors.remove(value);
                                      }
                                    }),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      AtelierCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SectionHeader(
                              title: AppStrings.get('defaultMood', locale),
                              subtitle: AppStrings.get('defaultMoodHint', locale),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 9,
                              runSpacing: 9,
                              children: [
                                for (final (value, key, emoji) in moods)
                                  AppPill(
                                    label: AppStrings.get(key, locale),
                                    emoji: emoji,
                                    selected: _defaultMood == value,
                                    onTap: () => setState(() => _defaultMood = value),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _SwitchCard(
                              emoji: '🫶',
                              title: AppStrings.get('preferComfort', locale),
                              subtitle: AppStrings.get('preferComfortHint', locale),
                              value: _preferComfort,
                              onChanged: (v) => setState(() => _preferComfort = v),
                            ),
                            const SizedBox(height: 10),
                            _SwitchCard(
                              emoji: '🔁',
                              title: AppStrings.get('avoidRepetition', locale),
                              subtitle: AppStrings.get('avoidRepetitionHint', locale),
                              value: _avoidRepetition,
                              onChanged: (v) => setState(() => _avoidRepetition = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      BrandButton(
                        label: state is ProfileSaving
                            ? AppStrings.get('saving', locale)
                            : AppStrings.get('savePreferences', locale),
                        icon: Icons.check_rounded,
                        loading: state is ProfileSaving,
                        onPressed: canSave
                            ? () {
                                context.read<ProfileBloc>().add(
                                      StyleProfileUpdateRequested({
                                        'preferredStyles': _selectedStyles.toList(),
                                        'preferredColors': _selectedColors.toList(),
                                        'sizes': <String>[],
                                        'defaultMood': _defaultMood,
                                        'preferComfort': _preferComfort,
                                        'avoidRepetition': _avoidRepetition,
                                      }),
                                    );
                              }
                            : null,
                      ),
                    ],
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

class _ColorPill extends StatelessWidget {
  final String label;
  final String colorName;
  final bool selected;
  final VoidCallback onTap;

  const _ColorPill({
    required this.label,
    required this.colorName,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PressableScale(
      onTap: onTap,
      scale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? palette.accentSoft : palette.surfaceAlt.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? palette.accent : palette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorDot(colorName: colorName, size: 13),
            const SizedBox(width: 7),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 12,
                    color: palette.ink,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: palette.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../weather/presentation/cubit/weather_cubit.dart';
import '../../../weather/presentation/widgets/weather_card.dart';
import '../../domain/entities/profile.dart';
import '../bloc/profile_bloc.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _openPage(BuildContext context, String path) async {
    final bloc = context.read<ProfileBloc>();
    await context.push(path);
    if (!mounted) return;
    bloc.add(ProfileLoadRequested());
  }

  String _initials(Profile profile) {
    final first = profile.firstName.trim();
    final last = profile.lastName.trim();
    final initials = '${first.isEmpty ? '' : first[0]}${last.isEmpty ? '' : last[0]}';
    return initials.isEmpty ? '?' : initials.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    return BlocProvider(
      create: (_) => getIt<ProfileBloc>()..add(ProfileLoadRequested()),
      child: Builder(
        builder: (blocContext) => Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: PageFrame(
              maxWidth: 1040,
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoading) {
                    return BrandLoader(label: AppStrings.get('loadingProfile', locale));
                  }
                  if (state is ProfileError) {
                    return EmptyState(
                      emoji: '🪞',
                      title: AppStrings.get('somethingWentWrong', locale),
                      message: state.message,
                      action: BrandButton(
                        label: AppStrings.get('retry', locale),
                        icon: Icons.refresh_rounded,
                        expanded: false,
                        small: true,
                        onPressed: () => blocContext
                            .read<ProfileBloc>()
                            .add(ProfileLoadRequested()),
                      ),
                    );
                  }
                  if (state is ProfileLoaded) {
                    final profile = state.profile;
                    final style = profile.styleProfile;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(0, 20, 0, 120),
                      children: [
                        StaggeredFadeIn(
                          child: _ProfileHero(
                            profile: profile,
                            initials: _initials(profile),
                            locale: locale,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (profile.city != null && profile.city!.isNotEmpty) ...[
                          BlocProvider(
                            create: (_) =>
                                getIt<WeatherCubit>()..loadWeather(profile.city!),
                            child: const WeatherCard(),
                          ),
                          const SizedBox(height: 18),
                        ],
                        Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                emoji: '🎨',
                                value: '${style?.preferredStyles.length ?? 0}',
                                label: AppStrings.plural(locale, style?.preferredStyles.length ?? 0, AppStrings.get('styleOne', locale), AppStrings.get('styleFew', locale), AppStrings.get('styleMany', locale)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MiniStat(
                                emoji: '🌈',
                                value: '${style?.preferredColors.length ?? 0}',
                                label: AppStrings.plural(locale, style?.preferredColors.length ?? 0, AppStrings.get('colorOne', locale), AppStrings.get('colorFew', locale), AppStrings.get('colorMany', locale)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MiniStat(
                                emoji: '📍',
                                value: profile.city?.isNotEmpty == true
                                    ? profile.city!
                                    : AppStrings.get('notSet', locale),
                                label: AppStrings.get('city', locale),
                                compactValue: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        SectionHeader(
                          title: AppStrings.get('yourAtelier', locale),
                          subtitle: AppStrings.get('yourAtelierHint', locale),
                        ),
                        const SizedBox(height: 12),
                        _MenuTile(
                          emoji: '✏️',
                          title: AppStrings.get('editProfile', locale),
                          subtitle: AppStrings.get('editProfileHint', locale),
                          onTap: () => _openPage(blocContext, '/profile/edit'),
                        ),
                        const SizedBox(height: 10),
                        _MenuTile(
                          emoji: '🎛️',
                          title: AppStrings.get('stylePreferences', locale),
                          subtitle: AppStrings.get('stylePreferencesHint', locale),
                          onTap: () => _openPage(blocContext, '/profile/style'),
                        ),
                        const SizedBox(height: 10),
                        _MenuTile(
                          emoji: '⚙️',
                          title: AppStrings.get('settings', locale),
                          subtitle: AppStrings.get('settingsHint', locale),
                          onTap: () => _openPage(blocContext, '/profile/settings'),
                        ),
                        const SizedBox(height: 22),
                        _LogoutTile(
                          locale: locale,
                          onTap: () => _confirmLogout(context, locale),
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, String locale) async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get('logout', locale)),
        content: Text(AppStrings.get('logoutConfirm', locale)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.get('cancel', locale)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.get('logout', locale)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await getIt<AuthRepository>().logout();
    if (!context.mounted) return;
    context.go('/login');
  }
}

class _ProfileHero extends StatelessWidget {
  final Profile profile;
  final String initials;
  final String locale;

  const _ProfileHero({
    required this.profile,
    required this.initials,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.heroGradient,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.2),
            blurRadius: 36,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 92,
                height: 92,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.32), width: 2),
                ),
                child: Text(
                  initials,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 34,
                        letterSpacing: 1,
                      ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${profile.firstName} ${profile.lastName}'.trim(),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      profile.email,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        AppStrings.get('styleMember', locale),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.86),
                              letterSpacing: 1.4,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String emoji;
  final String value;
  final String label;
  final bool compactValue;

  const _MiniStat({
    required this.emoji,
    required this.value,
    required this.label,
    this.compactValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AtelierCard(
      padding: const EdgeInsets.all(16),
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: compactValue ? 15 : 24,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.muted,
                  fontSize: 9,
                ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AtelierCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      shadow: false,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 15, color: palette.muted),
        ],
      ),
    );
  }
}

class _LogoutTile extends StatelessWidget {
  final String locale;
  final VoidCallback onTap;

  const _LogoutTile({required this.locale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AtelierCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      shadow: false,
      border: Border.all(color: palette.danger.withValues(alpha: 0.25)),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(Icons.logout_rounded, color: palette.danger, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              AppStrings.get('logout', locale),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: palette.danger),
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: palette.danger.withValues(alpha: 0.6)),
        ],
      ),
    );
  }
}

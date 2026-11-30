import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/enum_labels.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/weather_info.dart';
import '../cubit/weather_cubit.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;

    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        if (state is WeatherLoaded) {
          return _LoadedWeather(weather: state.weather, locale: locale);
        }

        if (state is WeatherLoading) {
          return _WeatherLoading(locale: locale);
        }

        if (state is WeatherError) {
          return _WeatherUnavailable(locale: locale);
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _WeatherLook {
  final List<Color> gradient;
  final Color foreground;
  final IconData icon;

  const _WeatherLook(this.gradient, this.foreground, this.icon);

  static _WeatherLook forCondition(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return const _WeatherLook(
          [Color(0xFFF6C56B), Color(0xFFE57E52)],
          Color(0xFF2A170D),
          Icons.wb_sunny_rounded,
        );
      case 'rain':
      case 'drizzle':
        return const _WeatherLook(
          [Color(0xFF7B9DB8), Color(0xFF42617C)],
          Colors.white,
          Icons.water_drop_rounded,
        );
      case 'snow':
        return const _WeatherLook(
          [Color(0xFFE4F1F7), Color(0xFFB3CFDF)],
          Color(0xFF16242B),
          Icons.ac_unit_rounded,
        );
      case 'thunderstorm':
        return const _WeatherLook(
          [Color(0xFF656A8E), Color(0xFF343750)],
          Colors.white,
          Icons.flash_on_rounded,
        );
      case 'fog':
        return const _WeatherLook(
          [Color(0xFFD4DAD8), Color(0xFF9AA8A4)],
          Color(0xFF1C2724),
          Icons.blur_on_rounded,
        );
      case 'windy':
        return const _WeatherLook(
          [Color(0xFFB2CDBE), Color(0xFF769887)],
          Color(0xFF11231A),
          Icons.air_rounded,
        );
      case 'hail':
        return const _WeatherLook(
          [Color(0xFFC9DCE8), Color(0xFF8FAFC4)],
          Color(0xFF16242B),
          Icons.grain_rounded,
        );
      default:
        return const _WeatherLook(
          [Color(0xFFC3CFD8), Color(0xFF8CA0B0)],
          Color(0xFF17232B),
          Icons.cloud_rounded,
        );
    }
  }
}

class _LoadedWeather extends StatelessWidget {
  final WeatherInfo weather;
  final String locale;

  const _LoadedWeather({required this.weather, required this.locale});

  @override
  Widget build(BuildContext context) {
    final look = _WeatherLook.forCondition(weather.condition);
    final description = locale == 'en'
        ? weather.description?.trim()
        : null;
    final subtitle = description?.isNotEmpty == true
        ? description!
        : weatherConditionLabel(weather.condition, locale);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.94, end: 1),
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value.clamp(0, 1), child: child),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: look.gradient,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: look.gradient.last.withValues(alpha: 0.28),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -54,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Icon(look.icon, color: look.foreground, size: 27),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              weather.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: look.foreground,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: look.foreground.withValues(alpha: 0.72),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${weather.temperature.toStringAsFixed(0)}°',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: look.foreground,
                              fontSize: 38,
                              height: 1,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Container(
                    height: 1,
                    color: look.foreground.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _WeatherMetric(
                        icon: Icons.thermostat_rounded,
                        label:
                            '${AppStrings.get('feelsLike', locale)} ${weather.feelsLike.toStringAsFixed(0)}°',
                        foreground: look.foreground,
                      ),
                      const SizedBox(width: 14),
                      _WeatherMetric(
                        icon: Icons.water_drop_outlined,
                        label: '${weather.humidity}%',
                        foreground: look.foreground,
                      ),
                      const SizedBox(width: 14),
                      _WeatherMetric(
                        icon: Icons.air_rounded,
                        label:
                            '${weather.windSpeed.toStringAsFixed(0)} ${AppStrings.get('wind', locale)}',
                        foreground: look.foreground,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foreground;

  const _WeatherMetric({
    required this.icon,
    required this.label,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: foreground.withValues(alpha: 0.66)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: 0.8),
                    letterSpacing: 0,
                    fontSize: 9,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherLoading extends StatelessWidget {
  final String locale;

  const _WeatherLoading({required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.22 : 0.04),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              AppStrings.get('lookingAtWeather', locale),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeatherUnavailable extends StatelessWidget {
  final String locale;

  const _WeatherUnavailable({required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        children: [
          const Text('🌫️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.get('weatherUnavailable', locale),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
            ),
          ),
        ],
      ),
    );
  }
}

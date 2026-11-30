import 'package:flutter/material.dart';

enum AppThemeType {
  light,
  dark,
  ocean,
  sunset,
  forest,
  lavender,
  roseGold,
}

/// The visual identity of the app lives in a [ThemeExtension] so that widgets
/// can use brand colors (canvas, ink, accent, butter) without hard-coding them.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentSoft,
    required this.accentInk,
    required this.sage,
    required this.butter,
    required this.danger,
    required this.heroGradient,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color line;
  final Color accent;
  final Color accentSoft;
  final Color accentInk;
  final Color sage;
  final Color butter;
  final Color danger;
  final List<Color> heroGradient;

  bool get isDark => brightness == Brightness.dark;

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? muted,
    Color? line,
    Color? accent,
    Color? accentSoft,
    Color? accentInk,
    Color? sage,
    Color? butter,
    Color? danger,
    List<Color>? heroGradient,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentInk: accentInk ?? this.accentInk,
      sage: sage ?? this.sage,
      butter: butter ?? this.butter,
      danger: danger ?? this.danger,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentInk: Color.lerp(accentInk, other.accentInk, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      butter: Color.lerp(butter, other.butter, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      heroGradient: [
        Color.lerp(heroGradient.first, other.heroGradient.first, t)!,
        Color.lerp(heroGradient.last, other.heroGradient.last, t)!,
      ],
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

class AppTheme {
  static const _palettes = <AppThemeType, AppPalette>{
    AppThemeType.light: AppPalette(
      brightness: Brightness.light,
      background: Color(0xFFF4EEE4),
      surface: Color(0xFFFFFBF4),
      surfaceAlt: Color(0xFFEDE3D5),
      ink: Color(0xFF1D1914),
      muted: Color(0xFF7B7063),
      line: Color(0xFFE5D8C7),
      accent: Color(0xFFD95F3B),
      accentSoft: Color(0xFFF7D9CB),
      accentInk: Color(0xFFFFF8F2),
      sage: Color(0xFF7B8D68),
      butter: Color(0xFFE9B949),
      danger: Color(0xFFB3403A),
      heroGradient: [Color(0xFFD95F3B), Color(0xFFB53D2A)],
    ),
    AppThemeType.dark: AppPalette(
      brightness: Brightness.dark,
      background: Color(0xFF12100E),
      surface: Color(0xFF1C1815),
      surfaceAlt: Color(0xFF27221D),
      ink: Color(0xFFF7F0E5),
      muted: Color(0xFFA99C8D),
      line: Color(0xFF352D25),
      accent: Color(0xFFFF8A65),
      accentSoft: Color(0xFF3E251D),
      accentInk: Color(0xFF1C0F0A),
      sage: Color(0xFFA4B78F),
      butter: Color(0xFFFFD166),
      danger: Color(0xFFFF8A80),
      heroGradient: [Color(0xFF5C2B1E), Color(0xFF2D1913)],
    ),
    AppThemeType.ocean: AppPalette(
      brightness: Brightness.dark,
      background: Color(0xFF0B1620),
      surface: Color(0xFF122330),
      surfaceAlt: Color(0xFF1A3141),
      ink: Color(0xFFEAF6F4),
      muted: Color(0xFF8FA9AD),
      line: Color(0xFF26414D),
      accent: Color(0xFF5ED0C4),
      accentSoft: Color(0xFF143B3A),
      accentInk: Color(0xFF04201E),
      sage: Color(0xFF9DD9C9),
      butter: Color(0xFFF0C36D),
      danger: Color(0xFFFF8A80),
      heroGradient: [Color(0xFF1E5866), Color(0xFF0D2833)],
    ),
    AppThemeType.sunset: AppPalette(
      brightness: Brightness.light,
      background: Color(0xFFFFF1E7),
      surface: Color(0xFFFFF9F3),
      surfaceAlt: Color(0xFFFFE2D1),
      ink: Color(0xFF2A1911),
      muted: Color(0xFF8B6A59),
      line: Color(0xFFF2D2BE),
      accent: Color(0xFFF26B3A),
      accentSoft: Color(0xFFFFD7C4),
      accentInk: Color(0xFF2A0D05),
      sage: Color(0xFF9B9C6A),
      butter: Color(0xFFF3B84B),
      danger: Color(0xFFC3472E),
      heroGradient: [Color(0xFFF68B5D), Color(0xFFD95A44)],
    ),
    AppThemeType.forest: AppPalette(
      brightness: Brightness.dark,
      background: Color(0xFF111A13),
      surface: Color(0xFF19241B),
      surfaceAlt: Color(0xFF243126),
      ink: Color(0xFFF0F4E8),
      muted: Color(0xFF9CAF98),
      line: Color(0xFF304131),
      accent: Color(0xFFA8C686),
      accentSoft: Color(0xFF2A3A22),
      accentInk: Color(0xFF101A0C),
      sage: Color(0xFFBBD3A2),
      butter: Color(0xFFEAC66B),
      danger: Color(0xFFFF9A8E),
      heroGradient: [Color(0xFF3C5435), Color(0xFF1D2E20)],
    ),
    AppThemeType.lavender: AppPalette(
      brightness: Brightness.light,
      background: Color(0xFFF5F0FA),
      surface: Color(0xFFFDFBFF),
      surfaceAlt: Color(0xFFECE2F4),
      ink: Color(0xFF241A2C),
      muted: Color(0xFF7C6B89),
      line: Color(0xFFE1D3ED),
      accent: Color(0xFF8B5CF6),
      accentSoft: Color(0xFFE7D9FF),
      accentInk: Color(0xFFFFFFFF),
      sage: Color(0xFF8E9B91),
      butter: Color(0xFFE7B84C),
      danger: Color(0xFFB54664),
      heroGradient: [Color(0xFF9D7BFA), Color(0xFF6D4BC9)],
    ),
    AppThemeType.roseGold: AppPalette(
      brightness: Brightness.light,
      background: Color(0xFFFBF0EC),
      surface: Color(0xFFFFF9F7),
      surfaceAlt: Color(0xFFF6E1D9),
      ink: Color(0xFF2A1A17),
      muted: Color(0xFF8B6C64),
      line: Color(0xFFEED4CA),
      accent: Color(0xFFC86B5A),
      accentSoft: Color(0xFFF5D8D0),
      accentInk: Color(0xFFFFF8F5),
      sage: Color(0xFF8C9A78),
      butter: Color(0xFFE4B45F),
      danger: Color(0xFFB4473A),
      heroGradient: [Color(0xFFD98A78), Color(0xFFB65B4B)],
    ),
  };

  static const _themeIcons = {
    AppThemeType.light: Icons.wb_sunny_rounded,
    AppThemeType.dark: Icons.dark_mode_rounded,
    AppThemeType.ocean: Icons.waves_rounded,
    AppThemeType.sunset: Icons.wb_twilight_rounded,
    AppThemeType.forest: Icons.forest_rounded,
    AppThemeType.lavender: Icons.local_florist_rounded,
    AppThemeType.roseGold: Icons.favorite_rounded,
  };

  static AppPalette paletteOf(AppThemeType type) => _palettes[type]!;

  static Color seedColor(AppThemeType type) => _palettes[type]!.accent;

  static IconData iconOf(AppThemeType type) => _themeIcons[type]!;

  static ThemeData getTheme(AppThemeType type) {
    final palette = _palettes[type]!;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: palette.brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: palette.accentInk,
      primaryContainer: palette.accentSoft,
      onPrimaryContainer: palette.ink,
      secondary: palette.sage,
      onSecondary: palette.brightness == Brightness.dark ? palette.background : palette.surface,
      secondaryContainer: palette.surfaceAlt,
      onSecondaryContainer: palette.ink,
      surface: palette.surface,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.surfaceAlt,
      outline: palette.line,
      error: palette.danger,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: 'Manrope',
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      extensions: [palette],
    );

    final body = base.textTheme.apply(
      bodyColor: palette.ink,
      displayColor: palette.ink,
      fontFamily: 'Manrope',
    );

    final textTheme = body.copyWith(
      displayLarge: _display(palette, 64, FontWeight.w600, 1.02, -2.2),
      displayMedium: _display(palette, 50, FontWeight.w600, 1.04, -1.8),
      displaySmall: _display(palette, 40, FontWeight.w600, 1.08, -1.3),
      headlineLarge: _display(palette, 34, FontWeight.w600, 1.12, -0.8),
      headlineMedium: _display(palette, 28, FontWeight.w600, 1.15, -0.5),
      headlineSmall: _display(palette, 24, FontWeight.w600, 1.18, -0.3),
      titleLarge: body.titleLarge?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        letterSpacing: -0.2,
        color: palette.ink,
      ),
      titleMedium: body.titleMedium?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 16,
        letterSpacing: -0.1,
        color: palette.ink,
      ),
      titleSmall: body.titleSmall?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 13,
        letterSpacing: 0.1,
        color: palette.ink,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontFamily: 'Manrope',
        fontSize: 16,
        height: 1.5,
        color: palette.ink,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontFamily: 'Manrope',
        fontSize: 14,
        height: 1.5,
        color: palette.ink,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontFamily: 'Manrope',
        fontSize: 12,
        height: 1.45,
        color: palette.muted,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 14,
        letterSpacing: 0.2,
        color: palette.ink,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 0.6,
        color: palette.muted,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w700,
        fontSize: 10,
        letterSpacing: 1.2,
        color: palette.muted,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: palette.ink, size: 22),
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 18,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceAlt.withValues(alpha: palette.isDark ? 0.55 : 0.48),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        hintStyle: textTheme.bodyMedium?.copyWith(color: palette.muted),
        labelStyle: textTheme.bodyMedium?.copyWith(color: palette.muted),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(color: palette.accent),
        prefixIconColor: palette.muted,
        suffixIconColor: palette.muted,
        border: _inputBorder(palette.line, 1),
        enabledBorder: _inputBorder(palette.line, 1),
        focusedBorder: _inputBorder(palette.accent, 1.6),
        errorBorder: _inputBorder(palette.danger, 1),
        focusedErrorBorder: _inputBorder(palette.danger, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.accentInk,
          disabledBackgroundColor: palette.surfaceAlt,
          disabledForegroundColor: palette.muted,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
          textStyle: textTheme.labelLarge,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.accentInk,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.line, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accent,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.surfaceAlt,
        selectedColor: palette.accentSoft,
        disabledColor: palette.surfaceAlt,
        side: BorderSide(color: palette.line, width: 1),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        labelStyle: textTheme.labelLarge?.copyWith(fontSize: 13),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(fontSize: 13, color: palette.ink),
        checkmarkColor: palette.accent,
        iconTheme: IconThemeData(color: palette.muted, size: 18),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? palette.accentInk : palette.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? palette.accent : palette.surfaceAlt,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: DividerThemeData(color: palette.line, space: 1, thickness: 1),
      iconTheme: IconThemeData(color: palette.ink, size: 22),
      listTileTheme: ListTileThemeData(
        iconColor: palette.ink,
        textColor: palette.ink,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: palette.surface),
        actionTextColor: palette.butter,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(20),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.accent,
        linearTrackColor: palette.surfaceAlt,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: palette.accentSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? palette.accent : palette.muted,
            size: 23,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected) ? palette.ink : palette.muted,
            letterSpacing: 0.3,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: palette.accentSoft,
        selectedIconTheme: IconThemeData(color: palette.accent, size: 24),
        unselectedIconTheme: IconThemeData(color: palette.muted, size: 22),
        selectedLabelTextStyle: textTheme.labelLarge,
        unselectedLabelTextStyle: textTheme.labelLarge?.copyWith(color: palette.muted),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.macOS: AtelierPageTransitionsBuilder(),
          TargetPlatform.windows: AtelierPageTransitionsBuilder(),
          TargetPlatform.linux: AtelierPageTransitionsBuilder(),
          TargetPlatform.android: AtelierPageTransitionsBuilder(),
          TargetPlatform.iOS: AtelierPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextStyle _display(
    AppPalette palette,
    double size,
    FontWeight weight,
    double height,
    double letterSpacing,
  ) {
    return TextStyle(
      fontFamily: 'Fraunces',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: palette.ink,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static AppThemeType fromId(String id) {
    return AppThemeType.values.firstWhere(
      (e) => e.name == id,
      orElse: () => AppThemeType.light,
    );
  }
}


/// A gentle fade + slide + settle transition shared by every platform.
class AtelierPageTransitionsBuilder extends PageTransitionsBuilder {
  const AtelierPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final offset = Tween<Offset>(
      begin: const Offset(0.035, 0),
      end: Offset.zero,
    ).animate(curved);
    final scale = Tween<double>(begin: 0.992, end: 1).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: offset,
        child: ScaleTransition(scale: scale, child: child),
      ),
    );
  }
}

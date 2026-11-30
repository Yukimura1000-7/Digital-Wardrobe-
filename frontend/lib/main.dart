import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/auth/auth_state_notifier.dart';
import 'core/di/injection.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/domain/repositories/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await configureDependencies();

  // Restore the session before the router is built, otherwise every cold start
  // lands on the login screen even though valid tokens are stored.
  await getIt<AuthRepository>().restoreSession();

  runApp(SmartWardrobeApp(authNotifier: getIt<AuthStateNotifier>()));
}

class SmartWardrobeApp extends StatefulWidget {
  final AuthStateNotifier authNotifier;

  const SmartWardrobeApp({super.key, required this.authNotifier});

  @override
  State<SmartWardrobeApp> createState() => _SmartWardrobeAppState();
}

class _SmartWardrobeAppState extends State<SmartWardrobeApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(authNotifier: widget.authNotifier);
  }

  @override
  void dispose() {
    _appRouter.router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, AppThemeType>(
        builder: (context, themeType) {
          return BlocBuilder<LocaleCubit, String>(
            builder: (context, locale) {
              return MaterialApp.router(
                title: locale == 'ru' ? 'Умный Гардероб' : 'Smart Wardrobe',
                theme: AppTheme.getTheme(themeType),
                themeAnimationDuration: const Duration(milliseconds: 560),
                themeAnimationCurve: Curves.easeOutCubic,
                routerConfig: _appRouter.router,
                debugShowCheckedModeBanner: false,
              );
            },
          );
        },
      ),
    );
  }
}

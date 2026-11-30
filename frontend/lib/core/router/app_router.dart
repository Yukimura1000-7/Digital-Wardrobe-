import 'package:go_router/go_router.dart';
import '../auth/auth_state_notifier.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/wardrobe/presentation/pages/wardrobe_page.dart';
import '../../features/wardrobe/presentation/pages/add_item_page.dart';
import '../../features/wardrobe/presentation/pages/item_detail_page.dart';
import '../../features/outfits/presentation/pages/recommendation_page.dart';
import '../../features/outfits/presentation/pages/outfit_history_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/style_preferences_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

class AppRouter {
  final AuthStateNotifier authNotifier;

  AppRouter({required this.authNotifier});

  static const _initialLocation =
      String.fromEnvironment('START_ROUTE', defaultValue: '/wardrobe');

  late final GoRouter router = GoRouter(
    initialLocation: _initialLocation,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final isAuthenticated = authNotifier.isAuthenticated;
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuthenticated && !loggingIn) return '/login';
      if (isAuthenticated && loggingIn) return '/wardrobe';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomePage(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const WardrobePage(),
          ),
          GoRoute(
            path: '/wardrobe',
            builder: (context, state) => const WardrobePage(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddItemPage(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => ItemDetailPage(
                  itemId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/outfits',
            builder: (context, state) => const RecommendationPage(),
            routes: [
              GoRoute(
                path: 'history',
                builder: (context, state) => const OutfitHistoryPage(),
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => const EditProfilePage(),
              ),
              GoRoute(
                path: 'style',
                builder: (context, state) => const StylePreferencesPage(),
              ),
              GoRoute(
                path: 'settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

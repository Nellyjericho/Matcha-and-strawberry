import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matcha_and_strawberry/core/widgets/app_shell_scaffold.dart';
import 'package:matcha_and_strawberry/features/ai_companion/presentation/companion_placeholder_screen.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_controller.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/auth_screen.dart';
import 'package:matcha_and_strawberry/features/auth/presentation/onboarding_screen.dart';
import 'package:matcha_and_strawberry/features/design_system/presentation/design_system_gallery_screen.dart';
import 'package:matcha_and_strawberry/features/planner/presentation/today_planner_screen.dart';
import 'package:matcha_and_strawberry/features/settings/presentation/settings_screen.dart';
import 'package:matcha_and_strawberry/features/wellness/presentation/wellness_screen.dart';

/// Named route paths for clean, refactor-safe navigation.
abstract final class AppRoutes {
  static const String auth = '/auth';
  static const String onboarding = '/onboarding';
  static const String today = '/today';
  static const String wellness = '/wellness';
  static const String companion = '/companion';
  static const String settings = '/settings';
  static const String designSystem = '/design-system';
}

/// Bridges Riverpod [sessionControllerProvider] updates into a [Listenable]
/// so [GoRouter] re-evaluates redirects without rebuilding the whole router.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    _subscription = ref.listen(
      sessionControllerProvider,
      (_, __) => notifyListeners(),
    );
  }

  late final ProviderSubscription<AsyncValue<SessionState>> _subscription;

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

/// Provides the application's [GoRouter] instance with auth & onboarding guards.
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.today,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == AppRoutes.designSystem) {
        return null;
      }

      final sessionAsync = ref.read(sessionControllerProvider);
      if (sessionAsync.isLoading && !sessionAsync.hasValue) {
        return location == AppRoutes.auth ? null : AppRoutes.auth;
      }

      final session = sessionAsync.value ?? const SessionState();

      if (!session.isSignedIn) {
        return location == AppRoutes.auth ? null : AppRoutes.auth;
      }

      if (session.needsOnboarding) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }

      if (location == AppRoutes.auth || location == AppRoutes.onboarding) {
        return AppRoutes.today;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.auth,
        name: 'auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.designSystem,
        name: 'design_system',
        builder: (context, state) => const DesignSystemGalleryScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                name: 'today',
                builder: (context, state) => const TodayPlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.wellness,
                name: 'wellness',
                builder: (context, state) => const WellnessScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.companion,
                name: 'companion',
                builder: (context, state) => const CompanionPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/journal/presentation/pages/journal_page.dart';
import '../../features/location/presentation/pages/location_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/viewmodels/onboarding_view_model.dart';
import '../../features/nearby/presentation/pages/nearby_page.dart';
import '../../features/prayer/presentation/pages/prayer_calendar_page.dart';
import '../../features/prayer/presentation/pages/prayer_page.dart';
import '../../features/notifications/presentation/pages/reminders_page.dart';
import '../../features/qibla/presentation/pages/qibla_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../shared/widgets/app_shell.dart';

// Create one shared router that knows all our application screens.
// Think of this router as a map showing how to reach different rooms.
final appRouterProvider = Provider<GoRouter>((ref) {
  // null while the saved onboarding flag is loading. The router listens to it
  // so the first launch lands on onboarding and never flashes the Prayer tab.
  final onboardingDone = ValueNotifier<bool?>(
    ref.read(onboardingCompleteProvider).value,
  );
  ref.listen(
    onboardingCompleteProvider,
    (_, next) => onboardingDone.value = next.value,
  );
  ref.onDispose(onboardingDone.dispose);

  final router = GoRouter(
    // Open Prayer; the redirect below sends first launches to onboarding.
    initialLocation: '/prayer',
    refreshListenable: onboardingDone,
    redirect: (context, state) {
      final done = onboardingDone.value;
      final path = state.uri.path;
      if (done == null) return path == '/loading' ? null : '/loading';
      if (done) {
        return path == '/loading' || path == '/onboarding' ? '/prayer' : null;
      }
      // Before onboarding is finished, only onboarding and the manual
      // location picker it opens are reachable.
      return path == '/onboarding' || path == '/location'
          ? null
          : '/onboarding';
    },

    // List every destination that the application currently supports.
    routes: [
      GoRoute(
        path: '/loading',
        builder: (context, state) => const SizedBox.shrink(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      // Keep a separate navigation history for each main tab.
      // This allows each tab to remember its own screen state.
      StatefulShellRoute.indexedStack(
        // Wrap the main screens inside our shared application shell.
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },

        // Each branch represents one main navigation tab.
        branches: [
          // Branch 1: Prayer.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/prayer',
                name: 'prayer',
                builder: (context, state) {
                  return const PrayerPage();
                },
              ),
            ],
          ),

          // Branch 2: Nearby.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/nearby',
                name: 'nearby',
                builder: (context, state) {
                  return const NearbyPage();
                },
              ),
            ],
          ),

          // Branch 3: Tracker (the journal). Its selected segment and date
          // stay put while the person visits other tabs.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journal',
                name: 'journal',
                builder: (context, state) => const JournalPage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: '/location',
        name: 'location',
        builder: (context, state) => const LocationPage(),
      ),
      // The monthly calendar opens above the Prayer tab.
      GoRoute(
        path: '/calendar',
        name: 'prayer-calendar',
        builder: (context, state) => const PrayerCalendarPage(),
      ),
      // The full-screen Qibla compass opens above the Prayer tab.
      GoRoute(
        path: '/qibla',
        name: 'qibla',
        builder: (context, state) => const QiblaPage(),
      ),
      // Settings is outside the tab navigation shell.
      // It opens as a separate screen above the main application.
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) {
          return const SettingsPage();
        },
        routes: [
          GoRoute(
            path: 'reminders',
            name: 'reminders',
            builder: (context, state) => const RemindersPage(),
          ),
        ],
      ),
    ],
  );

  // Clean up the router when the provider is destroyed.
  ref.onDispose(router.dispose);

  // Give the application access to its navigation system.
  return router;
});

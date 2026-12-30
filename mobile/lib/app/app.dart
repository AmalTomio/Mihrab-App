import 'dart:async';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../core/config/app_config.dart';
import '../core/l10n/language_view_model.dart';
import '../features/live_activity/presentation/viewmodels/live_activity_controller.dart';
import '../features/location/presentation/viewmodels/location_view_model.dart';
import '../features/settings/presentation/viewmodels/appearance_view_model.dart';
import '../features/settings/presentation/viewmodels/time_format_view_model.dart';
import 'router/app_router.dart';
import 'theme/mihrab_theme.dart';

// Both Flutter content and AdaptiveApp's native bars read the same appearance.
class MihrabApp extends ConsumerStatefulWidget {
  const MihrabApp({super.key});

  @override
  ConsumerState<MihrabApp> createState() => _MihrabAppState();
}

class _MihrabAppState extends ConsumerState<MihrabApp> {
  late final AppLifecycleListener _locationLifecycle;

  @override
  void initState() {
    super.initState();
    _locationLifecycle = AppLifecycleListener(onResume: _onResume);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshLocation());
  }

  @override
  void dispose() {
    _locationLifecycle.dispose();
    super.dispose();
  }

  void _onResume() {
    _refreshLocation();
    // Re-checks the next-prayer Live Activity (starts the controller on first use).
    unawaited(ref.read(liveActivityControllerProvider.notifier).sync());
  }

  void _refreshLocation() {
    if (mounted) {
      unawaited(ref.read(locationViewModelProvider.notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.watch(liveActivityControllerProvider); // keeps the activity in sync
    final preference =
        ref.watch(appearanceViewModelProvider).value ??
        AppearancePreference.system;
    final language =
        ref.watch(languageViewModelProvider).value ?? AppLanguage.en;
    final timeFormat =
        ref.watch(timeFormatViewModelProvider).value ??
        TimeFormatPreference.system;
    final media = MediaQuery.of(context);
    final brightness = switch (preference) {
      AppearancePreference.system => media.platformBrightness,
      AppearancePreference.light => Brightness.light,
      AppearancePreference.dark => Brightness.dark,
    };

    // AdaptiveApp 1.0.2 uses legacy theme types. In System mode it reads
    // MediaQuery for its toolbar, tab bar and status bar, so set it here.
    return MediaQuery(
      // The 12/24-hour override is applied here, so every screen that asks
      // MediaQuery.alwaysUse24HourFormatOf follows the Settings choice.
      data: media.copyWith(
        platformBrightness: brightness,
        alwaysUse24HourFormat: switch (timeFormat) {
          TimeFormatPreference.system => media.alwaysUse24HourFormat,
          TimeFormatPreference.hour12 => false,
          TimeFormatPreference.hour24 => true,
        },
      ),
      child: AdaptiveApp.router(
        title: AppConfig.appName,
        routerConfig: router,
        // English by default, never the device language.
        locale: language.locale,
        supportedLocales: [for (final l in AppLanguage.values) l.locale],
        // App-level delegates so Cupertino dialogs, date pickers and
        // Material widgets all find their localizations. The generated list
        // covers Flutter's own Material/Cupertino widgets (AdaptiveApp's
        // Android bars); the cupertino_ui and material_ui ones cover the
        // package widgets this app draws.
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...GlobalCupertinoLocalizations.delegates,
          ...GlobalMaterialLocalizations.delegates,
        ],
        builder: (context, child) => CupertinoTheme(
          data: CupertinoThemeData(
            brightness: brightness,
            // Mihrab green for Cupertino buttons and the native tab bar tint
            // (both fall back to iOS blue without it).
            primaryColor: MihrabTheme.accent,
            scaffoldBackgroundColor: MihrabTheme.background,
          ),
          child: child!,
        ),
      ),
    );
  }
}

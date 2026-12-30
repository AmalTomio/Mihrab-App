import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../health/presentation/widgets/backend_status_card.dart';
import '../../../live_activity/data/live_activity_bridge.dart';
import '../../../live_activity/presentation/viewmodels/live_activity_preference.dart';
import '../../../location/presentation/location_labels.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../../notifications/presentation/viewmodels/reminder_view_models.dart';
import '../viewmodels/haptics_view_model.dart';
import '../viewmodels/time_format_view_model.dart';
import '../viewmodels/appearance_view_model.dart';
import '../widgets/settings_tiles.dart';

// Every control here works. Anything not built yet is simply not listed.
// One card per section, a quiet heading above each, a green icon tile on
// every row. Choices use segmented controls (tick lists at large text).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language =
        ref.watch(languageViewModelProvider).value ?? AppLanguage.en;
    final timeFormat =
        ref.watch(timeFormatViewModelProvider).value ??
        TimeFormatPreference.system;

    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      appBar: AdaptiveAppBar(title: l10n.settingsTitle, useNativeToolbar: true),
      body: FoundationPage(
        children: [
          // ---- General ----
          SettingsHeading(l10n.settingsGeneral, first: true),
          SettingsCard(
            children: [
              const _LocationSetting(),
              SettingsChoiceTile<AppLanguage>(
                icon: MihrabGlyph.language,
                title: l10n.settingsLanguage,
                values: AppLanguage.values,
                current: language,
                labelOf: (value) => value.nativeName,
                onSelect: (value) =>
                    ref.read(languageViewModelProvider.notifier).select(value),
              ),
              const _AppearanceSetting(),
              SettingsChoiceTile<TimeFormatPreference>(
                icon: MihrabGlyph.timeFormat,
                title: l10n.settingsTimeFormat,
                values: TimeFormatPreference.values,
                current: timeFormat,
                labelOf: (value) => switch (value) {
                  TimeFormatPreference.system => l10n.timeFormatSystem,
                  TimeFormatPreference.hour12 => l10n.timeFormat12,
                  TimeFormatPreference.hour24 => l10n.timeFormat24,
                },
                onSelect: (value) => ref
                    .read(timeFormatViewModelProvider.notifier)
                    .select(value),
              ),
              const _HapticsSetting(),
            ],
          ),

          // ---- Prayer & Alerts ----
          SettingsHeading(l10n.settingsPrayerAlerts),
          const SettingsCard(
            children: [_RemindersSetting(), _LiveActivitiesSetting()],
          ),

          // ---- Tools ----
          SettingsHeading(l10n.settingsTools),
          SettingsCard(
            children: [
              SettingsTile(
                icon: MihrabGlyph.qibla,
                title: l10n.settingsToolsQibla,
                onTap: () => context.push('/qibla'),
              ),
            ],
          ),

          // ---- About ----
          SettingsHeading(l10n.settingsAbout),
          SettingsCard(
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aboutSources,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: MihrabTheme.space4),
                for (final line in [
                  l10n.aboutJakim,
                  l10n.aboutMuis,
                  l10n.aboutOsm,
                ]) ...[Text(line), const SizedBox(height: MihrabTheme.space4)],
              ],
            ),
            children: [
              SettingsTile(
                icon: MihrabGlyph.about,
                title: AppConfig.appName,
                value: l10n.aboutVersion(AppConfig.appVersion),
              ),
            ],
          ),

          // ---- Debug (debug builds only) ----
          if (kDebugMode) ...[
            SettingsHeading(l10n.settingsDeveloper),
            const BackendStatusCard(),
          ],
          const SizedBox(height: MihrabTheme.space24),
        ],
      ),
    );
  }
}

// Location: the place and zone that drive every prayer time.
class _LocationSetting extends ConsumerWidget {
  const _LocationSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(locationViewModelProvider).value;
    final chosen = location?.selection != null;
    return SettingsTile(
      icon: MihrabGlyph.location,
      title: l10n.settingsLocation,
      subtitle: chosen
          ? '${location!.headerTitle} · ${location.headerSubtitle}'
          : l10n.locationChoose,
      onTap: () => context.push('/location'),
    );
  }
}

// Appearance waits for storage before changing the theme, so a failed write
// stays visible instead of silently reverting.
class _AppearanceSetting extends ConsumerStatefulWidget {
  const _AppearanceSetting();

  @override
  ConsumerState<_AppearanceSetting> createState() => _AppearanceSettingState();
}

class _AppearanceSettingState extends ConsumerState<_AppearanceSetting> {
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _select(AppearancePreference preference) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref.read(appearanceViewModelProvider.notifier).select(preference);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final appearance = ref.watch(appearanceViewModelProvider);
    final problem = _saveFailed
        ? l10n.appearanceSaveFailed
        : appearance.hasError
        ? l10n.appearanceLoadFailed
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsChoiceTile<AppearancePreference>(
          icon: MihrabGlyph.appearance,
          title: l10n.settingsAppearance,
          values: AppearancePreference.values,
          current: appearance.value ?? AppearancePreference.system,
          enabled: !_saving && !appearance.isLoading,
          labelOf: (value) => switch (value) {
            AppearancePreference.system => l10n.appearanceSystem,
            AppearancePreference.light => l10n.appearanceLight,
            AppearancePreference.dark => l10n.appearanceDark,
          },
          onSelect: _select,
        ),
        if (problem != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              58,
              0,
              MihrabTheme.space16,
              MihrabTheme.space12,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                problem,
                style: TextStyle(
                  fontSize: 13,
                  color: context.resolve(MihrabTheme.error),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Opens Settings > Reminders and shows whether any reminder is on.
class _RemindersSetting extends ConsumerWidget {
  const _RemindersSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final on = ref.watch(remindersActiveProvider);
    return SettingsTile(
      icon: MihrabGlyph.notifications,
      title: l10n.settingsReminders,
      value: on ? l10n.stateOn : l10n.stateOff,
      onTap: () => context.push('/settings/reminders'),
    );
  }
}

// Next-prayer Live Activity switch. It is disabled when this device cannot
// show Live Activities, and explains when iOS Settings has them turned off.
class _LiveActivitiesSetting extends ConsumerWidget {
  const _LiveActivitiesSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(liveActivitiesEnabledProvider).value ?? true;
    final capabilities = ref.watch(liveActivityCapabilitiesProvider).value;
    final unsupported = capabilities != null && !capabilities.supported;
    final blocked =
        capabilities != null && capabilities.supported && !capabilities.enabled;
    return SettingsTile(
      icon: MihrabGlyph.liveActivity,
      title: l10n.settingsLiveActivities,
      liveSubtitle: true,
      subtitle: unsupported
          ? l10n.liveActivitiesUnsupported
          : blocked
          ? l10n.liveActivitiesBlocked
          : l10n.liveActivitiesFooter,
      trailing: CupertinoSwitch(
        value: enabled && !unsupported,
        activeTrackColor: context.resolve(MihrabTheme.accent),
        onChanged: unsupported
            ? null
            : (value) =>
                  ref.read(liveActivitiesEnabledProvider.notifier).set(value),
      ),
    );
  }
}

// Haptic feedback switch (used by the Qibla alignment buzz).
class _HapticsSetting extends ConsumerWidget {
  const _HapticsSetting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(hapticsViewModelProvider).value ?? true;
    return SettingsTile(
      icon: MihrabGlyph.haptics,
      title: AppLocalizations.of(context).settingsHaptics,
      trailing: CupertinoSwitch(
        value: on,
        activeTrackColor: context.resolve(MihrabTheme.accent),
        onChanged: (value) =>
            ref.read(hapticsViewModelProvider.notifier).setEnabled(value),
      ),
    );
  }
}

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../prayer/domain/prayer_models.dart';
import '../../../settings/presentation/widgets/settings_group.dart';
import '../../domain/reminder_prefs.dart';
import '../../domain/reminder_strings.dart';
import '../viewmodels/reminder_view_models.dart';

// Settings > Reminders. Everything starts off; turning a reminder on explains
// why iOS needs permission before asking for it.
class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild when the language changes (prayer names follow it).
    final strings = context.l10n;
    final prefs =
        ref.watch(reminderPrefsViewModelProvider).value ??
        const ReminderPrefs();
    final permission = ref.watch(notificationPermissionProvider).value;
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final model = ref.read(reminderPrefsViewModelProvider.notifier);

    // Changes that turn something on first make sure permission is asked once.
    Future<void> change(
      ReminderPrefs Function(ReminderPrefs) edit, {
      bool turnsOn = false,
    }) async {
      // Ask for notification permission when enabling a reminder.
      if (turnsOn && permission != true) {
        await askNotificationPermission(context, ref);
      }

      // Save the updated reminder preferences.
      await model.edit(edit);
    }

    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      appBar: AdaptiveAppBar(
        title: strings.remindersTitle,
        useNativeToolbar: true,
      ),
      body: FoundationPage(
        children: [
          if (prefs.anyEnabled && permission == false) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                strings.remindersPermissionOff,
                style: MihrabTheme.detail.copyWith(color: secondary),
              ),
            ),
            const SizedBox(height: MihrabTheme.space20),
          ],
          SettingsGroup(
            title: strings.settingsReminders,
            icon: MihrabGlyph.notifications,
            children: [
              for (final prayer in Prayer.values)
                _SwitchRow(
                  title: prayerName(prayer),
                  value: prefs.prayers.contains(prayer),
                  onChanged: (on) => change(
                    (p) => p.copyWith(
                      prayers: on
                          ? {...p.prayers, prayer}
                          : ({...p.prayers}..remove(prayer)),
                    ),
                    turnsOn: on,
                  ),
                ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.remindersWhen,
            footer: strings.remindersWhenFooter,
            children: [
              _SwitchRow(
                title: strings.remindersAtTime,
                value: prefs.atTime,
                onChanged: (on) => change((p) => p.copyWith(atTime: on)),
              ),
              _SwitchRow(
                title: strings.remindersBefore,
                value: prefs.before,
                onChanged: (on) => change((p) => p.copyWith(before: on)),
              ),
              if (prefs.before)
                FoundationRow(
                  title: strings.remindersMinutesBefore,
                  trailing: CupertinoSlidingSegmentedControl<int>(
                    groupValue: prefs.beforeMinutes,
                    children: {
                      for (final m in beforeMinuteOptions) m: Text('$m'),
                    },
                    onValueChanged: (m) {
                      if (m != null) {
                        change((p) => p.copyWith(beforeMinutes: m));
                      }
                    },
                  ),
                ),
              _SwitchRow(
                title: strings.remindersSound,
                value: !prefs.silent,
                onChanged: (on) => change((p) => p.copyWith(silent: !on)),
              ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.remindersFriday,
            footer: strings.remindersFridayFooter,
            children: [
              _SwitchRow(
                title: strings.remindersJumuah,
                value: prefs.jumuah,
                onChanged: (on) =>
                    change((p) => p.copyWith(jumuah: on), turnsOn: on),
              ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.remindersRamadan,
            footer: strings.remindersRamadanFooter,
            children: [
              _SwitchRow(
                title: strings.remindersSahur,
                value: prefs.sahur,
                onChanged: (on) =>
                    change((p) => p.copyWith(sahur: on), turnsOn: on),
              ),
              _SwitchRow(
                title: strings.remindersIftar,
                value: prefs.iftar,
                onChanged: (on) =>
                    change((p) => p.copyWith(iftar: on), turnsOn: on),
              ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.remindersKeepUpToDate,
            footer: strings.remindersKeepFooter,
            children: [
              _SwitchRow(
                title: strings.remindersDaily,
                value: prefs.dailyRefresh,
                onChanged: (on) =>
                    change((p) => p.copyWith(dailyRefresh: on), turnsOn: on),
              ),
              if (prefs.dailyRefresh)
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => _pickTime(context, prefs, change),
                  child: FoundationRow(
                    title: strings.remindersTime,
                    value: Text(_formatMinutes(prefs.dailyRefreshMinutes)),
                  ),
                ),
              _SwitchRow(
                title: strings.remindersWarn,
                value: prefs.refreshRequired,
                onChanged: (on) =>
                    change((p) => p.copyWith(refreshRequired: on), turnsOn: on),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FoundationRow(
      title: title,
      trailing: CupertinoSwitch(value: value, onChanged: onChanged),
    );
  }
}

String _formatMinutes(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

// Explain first, then show the system prompt. Used by Reminders and onboarding.
// The app-level Cupertino localizations make the dialog work as it is.
Future<void> askNotificationPermission(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final proceed = await showCupertinoDialog<bool>(
    context: context,
    barrierLabel: l10n.dismiss,
    builder: (context) => CupertinoAlertDialog(
      title: Text(l10n.notificationPermissionTitle),
      content: Text(l10n.notificationPermissionBody),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notificationPermissionNotNow),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.notificationPermissionContinue),
        ),
      ],
    ),
  );
  if (proceed == true) {
    await ref.read(notificationPermissionProvider.notifier).request();
  }
}

Future<void> _pickTime(
  BuildContext context,
  ReminderPrefs prefs,
  Future<void> Function(ReminderPrefs Function(ReminderPrefs)) change,
) {
  var minutes = prefs.dailyRefreshMinutes;
  return showCupertinoModalPopup<void>(
    context: context,
    builder: (context) => Container(
      height: 260,
      color: context.resolve(MihrabTheme.surface),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: CupertinoButton(
              onPressed: () {
                change((p) => p.copyWith(dailyRefreshMinutes: minutes));
                Navigator.pop(context);
              },
              child: Text(context.l10n.commonDone),
            ),
          ),
          Expanded(
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
              initialDateTime: DateTime(
                2000,
                1,
                1,
                minutes ~/ 60,
                minutes % 60,
              ),
              onDateTimeChanged: (d) => minutes = d.hour * 60 + d.minute,
            ),
          ),
        ],
      ),
    ),
  );
}

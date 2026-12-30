import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../settings/presentation/widgets/settings_tiles.dart';
import '../../../prayer/domain/calendar_date.dart';
import '../../../prayer/presentation/prayer_formatters.dart';
import '../../domain/journal_models.dart';
import '../../domain/ramadan.dart';
import '../viewmodels/journal_view_models.dart';
import 'journal_widgets.dart';

// Fasting records by Gregorian date plus the seasonal Ramadan information.
class FastingSection extends ConsumerWidget {
  const FastingSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(fastingProvider).value ?? const <FastingEntry>[];
    final model = ref.read(fastingProvider.notifier);
    final date = ref.watch(shownJournalDateProvider);
    final ramadan = ref.watch(ramadanProvider);
    final schedule = ref.watch(officialHijriProvider(date));
    final use24 = MediaQuery.alwaysUse24HourFormatOf(context);
    FastingEntry? current;
    for (final e in history) {
      if (e.date == date) current = e;
    }

    final times = ramadan.todayTimes;
    final today = ref.watch(journalTodayProvider).date;
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final count = {
      for (final s in FastingStatus.values)
        s: history.where((e) => e.status == s).length,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JournalDateBar(),
        const SizedBox(height: MihrabTheme.space8),
        JournalSummaryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date == today
                    ? '${context.l10n.journalFastingToday} · ${context.l10n.commonToday}'
                    : '${context.l10n.journalFastingToday} · ${formatGregorian(date)}',
                style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
              ),
              Text(
                _statusLabel(context, current?.status),
                style: MihrabTheme.title.copyWith(
                  color: context.resolve(MihrabTheme.text),
                ),
              ),
              const SizedBox(height: MihrabTheme.space4),
              Text(
                schedule == null
                    ? context.l10n.journalHijriNone
                    : context.l10n.journalHijriOfficial(
                        schedule.hijri.label,
                        schedule.source,
                      ),
                style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
              ),
            ],
          ),
        ),
        JournalSection(
          title: context.l10n.journalFastingHeading,
          footer: context.l10n.journalFastingNote,
          children: [
            _option(context, model, date, null, current),
            for (final status in FastingStatus.values)
              _option(context, model, date, status, current),
          ],
        ),
        SettingsHeading(context.l10n.journalRamadanHeading),
        if (times == null)
          JournalNote(_ramadanMessage(context.l10n, ramadan))
        else
          SettingsCard(
            footer: Text(_ramadanMessage(context.l10n, ramadan)),
            children: [
              SettingsTile(
                icon: MihrabGlyph.fajr,
                title: times.imsakIsOfficial
                    ? context.l10n.journalSahurImsak
                    : context.l10n.journalSahurFajr,
                value: formatSinceMidnight(times.sahurEnds, use24Hour: use24),
              ),
              SettingsTile(
                icon: MihrabGlyph.maghrib,
                title: context.l10n.journalIftar,
                value: formatSinceMidnight(times.iftar, use24Hour: use24),
              ),
            ],
          ),
        SettingsHeading(context.l10n.journalFastingHistory),
        if (history.isEmpty)
          SettingsCard(
            children: [
              JournalEmptyState(
                icon: MihrabGlyph.calendar,
                text: context.l10n.journalFastingHistoryEmpty,
              ),
            ],
          )
        else
          SettingsCard(
            footer: Text(
              context.l10n.journalFastingSummary(
                count[FastingStatus.completed]!,
                count[FastingStatus.notFasted]!,
                count[FastingStatus.exempted]!,
              ),
            ),
            children: [
              for (final entry in history.take(60))
                SettingsTile(
                  icon: _statusGlyph(entry.status),
                  title: formatGregorian(entry.date),
                  value: _statusLabel(context, entry.status),
                  onTap: () =>
                      ref.read(journalDateProvider.notifier).select(entry.date),
                ),
            ],
          ),
      ],
    );
  }

  MihrabGlyph _statusGlyph(FastingStatus? status) => switch (status) {
    null => MihrabGlyph.calendar,
    FastingStatus.completed => MihrabGlyph.statusOk,
    FastingStatus.notFasted => MihrabGlyph.notFasted,
    FastingStatus.exempted => MihrabGlyph.statusWarning,
  };

  // One selectable status row. A null status means "not recorded".
  Widget _option(
    BuildContext context,
    FastingViewModel model,
    CalendarDate date,
    FastingStatus? status,
    FastingEntry? current,
  ) {
    return JournalCheckRow(
      icon: _statusGlyph(status),
      title: _statusLabel(context, status),
      checked: current?.status == status,
      singleChoice: true,
      onPressed: () => model.setStatus(date, status),
    );
  }

  // Status text for one fasting choice. Null means "not recorded".
  String _statusLabel(BuildContext context, FastingStatus? status) {
    final strings = context.l10n;
    return switch (status) {
      null => strings.journalStatusUnrecorded,
      FastingStatus.completed => strings.journalStatusCompleted,
      FastingStatus.notFasted => strings.journalStatusNotFasted,
      FastingStatus.exempted => strings.journalStatusExempted,
    };
  }

  String _ramadanMessage(AppLocalizations strings, RamadanInfo info) {
    switch (info.support) {
      case RamadanSupport.noTimetable:
        return strings.journalRamadanNoTimetable;
      case RamadanSupport.hijriUnavailable:
        return strings.journalRamadanUnavailable;
      case RamadanSupport.available:
        if (info.todayIsRamadan) {
          return strings.journalRamadanToday(
            info.todayHijri!.day,
            info.todayHijri!.label,
          );
        }
        if (info.dates.isEmpty) return strings.journalRamadanNone;
        return strings.journalRamadanUpcoming(
          formatGregorian(info.dates.first),
          formatGregorian(info.dates.last),
          info.dates.length,
        );
    }
  }
}

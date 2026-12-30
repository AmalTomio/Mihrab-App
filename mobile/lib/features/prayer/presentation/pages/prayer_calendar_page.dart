import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../domain/calendar_date.dart';
import '../../domain/dashboard_snapshot.dart';
import '../../domain/hijri_format.dart';
import '../prayer_formatters.dart';
import '../viewmodels/dashboard_view_model.dart';
import '../viewmodels/hijri_view_model.dart';

// A month grid backed by the cached official timetable. Days without an
// official record are dimmed and cannot be opened.
class PrayerCalendarPage extends ConsumerStatefulWidget {
  const PrayerCalendarPage({super.key});

  @override
  ConsumerState<PrayerCalendarPage> createState() => _PrayerCalendarPageState();
}

class _PrayerCalendarPageState extends ConsumerState<PrayerCalendarPage> {
  // First day of the month on screen. Null until we know the shown date.
  CalendarDate? _month;

  void _open(CalendarDate date) {
    ref.read(dashboardViewModelProvider.notifier).selectDate(date);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context); // rebuild on language change
    final snapshot = ref.watch(dashboardViewModelProvider).snapshot;
    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      appBar: AdaptiveAppBar(
        title: context.l10n.calendarTitle,
        useNativeToolbar: true,
      ),
      body: FoundationPage(
        children: [
          if (snapshot == null)
            Text(
              context.l10n.calendarEmpty,
              style: MihrabTheme.detail.copyWith(
                color: context.resolve(MihrabTheme.secondaryText),
              ),
            )
          else
            _MonthView(
              snapshot: snapshot,
              month:
                  _month ??
                  CalendarDate(snapshot.date.year, snapshot.date.month, 1),
              onMonth: (month) => setState(() => _month = month),
              onOpen: _open,
            ),
        ],
      ),
    );
  }
}

class _MonthView extends StatelessWidget {
  const _MonthView({
    required this.snapshot,
    required this.month,
    required this.onMonth,
    required this.onOpen,
  });

  final DashboardSnapshot snapshot;
  final CalendarDate month;
  final ValueChanged<CalendarDate> onMonth;
  final ValueChanged<CalendarDate> onOpen;

  @override
  Widget build(BuildContext context) {
    final schedule = snapshot.schedule;
    // "Today" in the timetable's own time zone, from the same clock.
    final today = snapshot.status?.today;
    final first = schedule.firstDate!;
    final last = schedule.lastDate!;
    // DateTime.utc rolls month 0 and 13 into the neighbouring year for us.
    CalendarDate firstOfMonth(int offset) {
      final moved = DateTime.utc(month.year, month.month + offset, 1);
      return CalendarDate(moved.year, moved.month, 1);
    }

    final prevMonth = firstOfMonth(-1);
    final nextMonth = firstOfMonth(1);
    final canPrevious = !(prevMonth.addDays(prevMonth.daysInMonth - 1) < first);
    final canNext = !(nextMonth > last);

    // Leading blanks so the 1st lands under its weekday (Monday first).
    final blanks = month.weekday - 1;
    final cells = <CalendarDate?>[
      for (var i = 0; i < blanks; i++) null,
      for (var d = 1; d <= month.daysInMonth; d++)
        CalendarDate(month.year, month.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _MonthButton(
              label: context.l10n.calendarPreviousMonth,
              glyph: MihrabGlyph.previous,
              onPressed: canPrevious ? () => onMonth(prevMonth) : null,
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  formatMonth(month),
                  textAlign: TextAlign.center,
                  style: MihrabTheme.title.copyWith(
                    color: context.resolve(MihrabTheme.text),
                  ),
                ),
              ),
            ),
            _MonthButton(
              label: context.l10n.calendarNextMonth,
              glyph: MihrabGlyph.next,
              onPressed: canNext ? () => onMonth(nextMonth) : null,
            ),
          ],
        ),
        const SizedBox(height: MihrabTheme.space12),
        FoundationGroup(
          child: Padding(
            padding: const EdgeInsets.all(MihrabTheme.space8),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final name in weekdayNames[AppLanguage.current]!)
                      Expanded(
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          style: MihrabTheme.detail.copyWith(
                            color: context.resolve(MihrabTheme.secondaryText),
                          ),
                        ),
                      ),
                  ],
                ),
                for (var row = 0; row < cells.length ~/ 7; row++)
                  Row(
                    children: [
                      for (final date in cells.skip(row * 7).take(7))
                        Expanded(
                          child: date == null
                              ? const SizedBox(
                                  height: MihrabTheme.touchTarget + 14,
                                )
                              : _DayCell(
                                  date: date,
                                  hasData: schedule.dayFor(date) != null,
                                  isToday: date == today,
                                  isShown: date == snapshot.date,
                                  onOpen: onOpen,
                                ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: MihrabTheme.space12),
        Text(
          context.l10n.calendarDimmedNote,
          style: MihrabTheme.detail.copyWith(
            color: context.resolve(MihrabTheme.secondaryText),
          ),
        ),
        const SizedBox(height: MihrabTheme.space8),
        Text(
          context.l10n.calendarHijriNote,
          style: MihrabTheme.detail.copyWith(
            color: context.resolve(MihrabTheme.secondaryText),
          ),
        ),
      ],
    );
  }
}

class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.label,
    required this.glyph,
    required this.onPressed,
  });

  final String label;
  final MihrabGlyph glyph;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(MihrabTheme.touchTarget),
        onPressed: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.35 : 1,
          child: MihrabIcon(glyph, color: MihrabTheme.accent),
        ),
      ),
    );
  }
}

// Today is filled, the date shown on the Prayer tab is outlined.
class _DayCell extends ConsumerWidget {
  const _DayCell({
    required this.date,
    required this.hasData,
    required this.isToday,
    required this.isShown,
    required this.onOpen,
  });

  final CalendarDate date;
  final bool hasData;
  final bool isToday;
  final bool isShown;
  final ValueChanged<CalendarDate> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Official Hijri first; calculated only when no official date exists.
    final hijri = ref.watch(displayHijriProvider(date));
    final accent = context.resolve(MihrabTheme.accent);
    final textColor = isToday
        ? context.resolve(MihrabTheme.accentSurface)
        : context.resolve(
            hasData ? MihrabTheme.text : MihrabTheme.secondaryText,
          );
    final label = [
      formatLongDate(date),
      if (hijri != null)
        hijri.official
            ? context.l10n.hijriOfficialSemantics(
                formatHijriRomanized(
                  hijri.date,
                  suffix: context.l10n.hijriYearSuffix,
                ),
              )
            : context.l10n.hijriCalculatedSemantics(
                formatHijriRomanized(
                  hijri.date,
                  suffix: context.l10n.hijriYearSuffix,
                ),
              ),
      if (isToday) context.l10n.calendarTodaySemantics,
      if (!hasData) context.l10n.calendarNoTimetableSemantics,
    ].join(', ');

    return Semantics(
      label: label,
      button: hasData,
      selected: isShown,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: hasData ? () => onOpen(date) : null,
        child: SizedBox(
          height: MihrabTheme.touchTarget + 14,
          child: Center(
            child: Opacity(
              opacity: hasData ? 1 : 0.4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday ? accent : null,
                      border: isShown && !isToday
                          ? Border.all(color: accent, width: 1.5)
                          : null,
                    ),
                    child: Text(
                      '${date.day}',
                      style: MihrabTheme.body.copyWith(
                        color: textColor,
                        fontWeight: isToday ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  // Small Hijri day under the date; "≈" marks a calculated one.
                  Text(
                    hijri == null
                        ? ''
                        : '${hijri.official ? '' : '≈'}${hijri.date.day}',
                    style: MihrabTheme.detail.copyWith(
                      fontSize: 10,
                      height: 1.2,
                      color: context.resolve(MihrabTheme.secondaryText),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

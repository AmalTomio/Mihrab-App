import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show PlatformInfo;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_disclosure.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../notifications/presentation/viewmodels/reminder_view_models.dart';
import '../../domain/dashboard_snapshot.dart';
import '../../domain/prayer_models.dart';
import '../prayer_formatters.dart';
import '../viewmodels/dashboard_view_model.dart';
import '../widgets/prayer_countdown.dart';
import '../widgets/prayer_dashboard_header.dart';
import '../widgets/prayer_layout_section.dart';

// This is the main Prayer page.
// It displays official prayer times using the existing dashboard state.
class PrayerPage extends ConsumerStatefulWidget {
  const PrayerPage({super.key});

  @override
  ConsumerState<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends ConsumerState<PrayerPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();

    // Refresh the dashboard when the user returns to the app.
    // The date or prayer timetable might have changed.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(dashboardViewModelProvider.notifier).onResume(),
    );
  }

  @override
  void dispose() {
    // Stop listening when this page is removed.
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild the page when the application language changes.
    Localizations.localeOf(context);

    // Watch the latest prayer dashboard information.
    final state = ref.watch(dashboardViewModelProvider);

    // Keep prayer reminders synchronized with the timetable.
    ref.watch(reminderSyncProvider);

    final snapshot = state.snapshot;

    // Read the application's current time format.
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);

    return FoundationPage(
      // Keep the existing native iOS floating navigation bar.
      hasFloatingTabBar: PlatformInfo.isIOS26OrHigher(),

      // Keep the location, calendar and Qibla header unchanged.
      pinnedHeader: const PrayerDashboardHeader(),

      children: [
        // Show the next prayer card exactly once.
        _NextPrayer(state: state, use24Hour: use24Hour),

        const SizedBox(height: MihrabTheme.space8),

        // Let users browse different days when data is available.
        if (snapshot != null) ...[
          _DateNavigator(snapshot: snapshot),
          const SizedBox(height: MihrabTheme.space4),
        ],

        // The five obligatory prayers as a grid (default) or the list.
        PrayerLayoutSection(
          snapshot: snapshot,
          use24Hour: use24Hour,
          listBody: FoundationGroup(
            child: Column(
              children: [
                for (final (index, prayer) in Prayer.values.indexed) ...[
                  if (index > 0) const FoundationDivider(),
                  _PrayerRow(
                    prayer: prayer,
                    snapshot: snapshot,
                    use24Hour: use24Hour,
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: MihrabTheme.space8),

        // Keep additional prayer times inside an expandable section.
        FoundationDisclosure(
          title: context.l10n.prayerAdditionalTimes,
          icon: MihrabGlyph.additionalTimes,
          child: _Supplementary(snapshot: snapshot, use24Hour: use24Hour),
        ),

        const SizedBox(height: MihrabTheme.space8),

        // Explain where the prayer timetable came from.
        _SourceNote(state: state),
      ],
    );
  }
}

// ============================================================
// NEXT PRAYER CARD
// ============================================================

// Display the next prayer and its countdown.
// Only the countdown widget needs to update every second.
class _NextPrayer extends StatelessWidget {
  const _NextPrayer({required this.state, required this.use24Hour});

  final DashboardState state;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    // Read colours from our existing light and dark theme.
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final accent = context.resolve(MihrabTheme.accent);
    final primary = context.resolve(MihrabTheme.text);

    // Get the upcoming prayer from the dashboard.
    final strings = context.l10n;
    final next = state.snapshot?.status?.next;

    final String title;
    String? detail;

    // Decide what to display depending on the timetable status.
    // Never show a made-up prayer time when official data is missing.
    switch (state.status) {
      case DashboardStatus.loading:
        title = strings.prayerLoading;

      case DashboardStatus.noLocation:
        title = strings.prayerChooseLocation;

      case DashboardStatus.unsupported:
        title = strings.prayerUnsupported;

      case DashboardStatus.unavailable:
        title = strings.prayerScheduleUnavailable;

        detail = state.issue == null ? null : issueMessage(state.issue!);

      case DashboardStatus.ready:
        if (next != null) {
          // Combine the prayer name and its official time.
          title =
              '${next.prayer.label}  '
              '${formatInstant(next.time, use24Hour: use24Hour)}';

          // After Isha, the next prayer may be tomorrow's Fajr.
          if (next.date != state.snapshot!.status!.today) {
            detail = strings.prayerTomorrow;
          }
        } else {
          title = strings.prayerNextUnavailable;

          detail = state.snapshot!.day == null
              ? strings.prayerNoTimetableToday
              : strings.prayerNextDayMissing;
        }
    }

    // Reuse the existing countdown widget.
    // Show a placeholder when there is no valid prayer time.
    final Widget countdown =
        state.status == DashboardStatus.ready && next != null
        ? PrayerCountdown(target: next.time)
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${strings.prayerCountdown}  '),
                TextSpan(
                  text: '—:—:—',
                  semanticsLabel: strings.prayerCountdownUnavailable,
                  style: MihrabTheme.time,
                ),
              ],
            ),
            style: MihrabTheme.detail.copyWith(color: secondary),
          );

    return FoundationGroup(
      color: MihrabTheme.accentSurface,
      child: Padding(
        // Reduce the card's height without making text too small.
        padding: const EdgeInsets.symmetric(
          horizontal: MihrabTheme.space16,
          vertical: MihrabTheme.space12,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // Put the heading and countdown on the same row.
            // Wrap allows them to move onto separate lines when
            // the user increases the device's text size.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: MihrabTheme.space8,
                runSpacing: MihrabTheme.space4,

                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      strings.prayerNextHeading,
                      style: MihrabTheme.heading.copyWith(color: accent),
                    ),
                  ),

                  countdown,
                ],
              ),
            ),

            const SizedBox(height: MihrabTheme.space4),

            // Make the prayer name and time easy to read.
            // At large text the name and time sit on separate lines so the
            // time ("1:11 PM") is never split.
            if (next != null &&
                state.status == DashboardStatus.ready &&
                MediaQuery.textScalerOf(context).scale(1) > 1.6) ...[
              Text(
                next.prayer.label,
                style: MihrabTheme.title.copyWith(color: primary),
              ),
              Text(
                formatInstant(next.time, use24Hour: use24Hour),
                softWrap: false,
                style: MihrabTheme.title.copyWith(color: primary),
              ),
            ] else
              Text(title, style: MihrabTheme.title.copyWith(color: primary)),

            // Keep important messages visible, including
            // unavailable timetables and tomorrow's prayer.
            if (detail != null) ...[
              const SizedBox(height: MihrabTheme.space4),

              Text(
                detail,
                style: MihrabTheme.detail.copyWith(color: secondary),
              ),
            ],

            // With no usable location there is nothing else to tap, so offer
            // a direct way to pick one.
            if (state.status == DashboardStatus.unsupported)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                onPressed: () => context.push('/location'),
                child: Text(
                  strings.prayerChooseLocationAction,
                  style: MihrabTheme.detail.copyWith(color: accent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DATE NAVIGATION
// ============================================================

// Allow the user to view previous days, future days
// or open the full prayer calendar.
class _DateNavigator extends ConsumerWidget {
  const _DateNavigator({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.read(dashboardViewModelProvider.notifier);

    final accent = context.resolve(MihrabTheme.accent);

    return Row(
      children: [
        // Move to the previous day.
        _IconButton(
          label: context.l10n.commonPreviousDay,
          glyph: MihrabGlyph.previous,
          onPressed: snapshot.hasPrevious ? model.goToPreviousDay : null,
        ),

        // Display the date currently selected by the user.
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              snapshot.isToday
                  ? context.l10n.commonToday
                  : formatGregorian(snapshot.date),

              textAlign: TextAlign.center,

              style: MihrabTheme.body.copyWith(
                color: context.resolve(MihrabTheme.text),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),

        // Let the user return to today after browsing other days.
        if (!snapshot.isToday)
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space8),

            minimumSize: const Size(0, MihrabTheme.touchTarget),

            onPressed: model.goToToday,

            child: Text(
              context.l10n.commonToday,
              style: MihrabTheme.detail.copyWith(color: accent),
            ),
          ),

        // Move to the next day.
        _IconButton(
          label: context.l10n.commonNextDay,
          glyph: MihrabGlyph.next,
          onPressed: snapshot.hasNext ? model.goToNextDay : null,
        ),

        // Open the existing calendar page.
        _IconButton(
          label: context.l10n.prayerOpenCalendar,
          glyph: MihrabGlyph.calendar,
          color: MihrabTheme.secondaryText,
          onPressed: () => context.push('/calendar'),
        ),
      ],
    );
  }
}

// ============================================================
// REUSABLE ICON BUTTON
// ============================================================

// A small icon button with a comfortable touch area.
// VoiceOver can explain what each button does.
class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.label,
    required this.glyph,
    required this.onPressed,
    this.color,
  });

  final String label;
  final MihrabGlyph glyph;
  final VoidCallback? onPressed;
  final CupertinoDynamicColor? color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,

      child: CupertinoButton(
        padding: EdgeInsets.zero,

        // Keep the original accessible touch target.
        minimumSize: const Size.square(MihrabTheme.touchTarget),

        pressedOpacity: MihrabTheme.pressedOpacity,
        onPressed: onPressed,

        child: Opacity(
          // Make disabled buttons appear less prominent.
          opacity: onPressed == null ? 0.35 : 1,

          child: MihrabIcon(glyph, color: color ?? MihrabTheme.accent),
        ),
      ),
    );
  }
}

// ============================================================
// DAILY PRAYER ROW
// ============================================================

// Display one of the five obligatory prayers.
// The current and next prayers receive a visible text label.
class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.snapshot,
    required this.use24Hour,
  });

  final Prayer prayer;
  final DashboardSnapshot? snapshot;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    // Same current/next logic as the grid tiles.
    final status = PrayerStatus(context, prayer, snapshot);
    final time = status.time;
    final isNext = status.isNext;
    final tag = status.tag;
    final accent = context.resolve(MihrabTheme.accent);

    final row = FoundationRow(
      title: prayer.label,
      icon: prayerGlyphs[prayer],

      // Quiet secondary line: how many rakaat this prayer has.
      subtitle: context.l10n.prayerRakaat(prayer.rakaat),

      // Show the Now or Next indicator when applicable.
      trailing: tag == null
          ? null
          // Flexible lets a long Malay tag wrap instead of overflowing.
          : Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  tag,
                  textAlign: TextAlign.end,
                  style: MihrabTheme.detail.copyWith(color: accent),
                ),
              ),
            ),

      // Display the official prayer time.
      // Missing values are shown as a dash.
      value: time == null
          ? Text(
              '—',
              semanticsLabel: context.l10n.prayerTimeUnavailable,
              style: MihrabTheme.time,
            )
          : Text(
              formatSinceMidnight(time, use24Hour: use24Hour),

              style: MihrabTheme.time.copyWith(
                color: tag == null ? null : accent,
                fontWeight: tag == null ? null : FontWeight.w600,
              ),
            ),
    );

    // Help VoiceOver identify the current or next prayer.
    return tag == null
        ? row
        : Semantics(
            label: isNext
                ? context.l10n.prayerSemanticsNext(prayer.label)
                : context.l10n.prayerSemanticsCurrent(prayer.label),

            child: row,
          );
  }
}

// ============================================================
// ADDITIONAL PRAYER TIMES
// ============================================================

// Display supplementary Islamic times.
// This section remains collapsed by default.
class _Supplementary extends StatelessWidget {
  const _Supplementary({required this.snapshot, required this.use24Hour});

  final DashboardSnapshot? snapshot;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final day = snapshot?.day;
    final lastThird = snapshot?.lastThird;

    // Format an official time when the provider supplies it.
    // Never invent a value for a missing official time.
    Widget official(Duration? value) => value == null
        ? Text(
            context.l10n.prayerNotProvided,
            semanticsLabel: context.l10n.prayerNotProvidedSemantics,
          )
        : Text(
            formatSinceMidnight(value, use24Hour: use24Hour),
            style: MihrabTheme.time,
          );

    return Column(
      children: [
        // Imsak is a precaution before fasting begins.
        FoundationRow(
          title: context.l10n.prayerImsak,
          value: official(day?.imsak),
        ),

        const FoundationDivider(),

        // Syuruk is the sunrise time.
        FoundationRow(
          title: context.l10n.prayerSyuruk,
          value: official(day?.sunrise),
        ),

        const FoundationDivider(),

        // Show Dhuha when supplied by the official timetable.
        FoundationRow(
          title: context.l10n.prayerDhuha,
          value: official(day?.dhuha),
        ),

        const FoundationDivider(),

        // The last third of the night is calculated using
        // Maghrib and the following day's Fajr.
        FoundationRow(
          title: context.l10n.prayerLastThird,

          value: lastThird == null
              ? Text(
                  context.l10n.prayerUnavailable,
                  semanticsLabel: context.l10n.prayerLastThirdSemantics,
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,

                  children: [
                    Text(
                      formatInstant(lastThird, use24Hour: use24Hour),
                      style: MihrabTheme.time,
                    ),

                    Text(context.l10n.prayerCalculated),
                  ],
                ),
        ),

        // Preserve the explanation about Imsak and
        // the calculated last third of the night.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            MihrabTheme.space16,
            MihrabTheme.space4,
            MihrabTheme.space16,
            MihrabTheme.space12,
          ),

          child: Text(
            context.l10n.prayerSupplementNote,

            style: MihrabTheme.detail.copyWith(
              color: context.resolve(MihrabTheme.secondaryText),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// TIMETABLE SOURCE INFORMATION
// ============================================================

// Explain where the timetable came from, when it was saved
// and whether there are any problems with the information.
class _SourceNote extends StatelessWidget {
  const _SourceNote({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final snapshot = state.snapshot;

    // Each message contains text and a warning status.
    final lines = <(String, bool)>[];

    if (snapshot != null) {
      // Find the timetable belonging to the selected date.
      final timetable = snapshot.schedule.timetableFor(snapshot.date);

      if (timetable != null) {
        // Quiet attribution: "JAKIM · Saved 14 Dec".
        lines.add((
          '${timetable.authority} · ${context.l10n.headerSavedChip(formatShortDate(snapshot.schedule.localDate(timetable.downloadedAt)))}',
          false,
        ));

        // Warn the user when the provider marks the data as stale.
        if (timetable.stale) {
          lines.add((context.l10n.prayerStale, true));
        }

        // Warn when some dates are missing from the timetable.
        if (!timetable.complete) {
          lines.add((context.l10n.prayerIncomplete, true));
        }
      }

      // Tell the user if no official schedule exists for this date.
      if (snapshot.day == null) {
        lines.add((context.l10n.prayerNoTimetableDate, true));
      }
    }

    final issue = state.issue;

    // Explain refresh problems without hiding valid cached data.
    if (issue != null && snapshot != null) {
      lines.add((context.l10n.prayerShowingSaved(issueMessage(issue)), true));
    }

    // Do not create unnecessary empty space.
    if (lines.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space4),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Use warning colours for problems and secondary
          // colours for ordinary source information.
          for (final (text, warn) in lines)
            Text(
              text,

              style: MihrabTheme.detail.copyWith(
                color: context.resolve(
                  warn ? MihrabTheme.warning : MihrabTheme.secondaryText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

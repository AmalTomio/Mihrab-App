import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../location/presentation/location_labels.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../../qibla/presentation/widgets/connected_qibla_compass.dart';
import '../../domain/hijri_format.dart';
import '../viewmodels/dashboard_view_model.dart';
import '../viewmodels/hijri_view_model.dart';

// Display the location, prayer zone, official Hijri date and Qibla compass at the top of the Prayer dashboard.
class PrayerDashboardHeader extends ConsumerWidget {
  const PrayerDashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rebuild when the language changes.
    Localizations.localeOf(context);

    // Watch the user's selected location.
    final location =
        ref.watch(locationViewModelProvider).value ??
        const PrayerLocationState();

    // Read the current prayer timetable information.
    final snapshot = ref.watch(dashboardViewModelProvider).snapshot;
    final timetable = snapshot?.schedule.timetableFor(snapshot.date);

    final secondary = context.resolve(MihrabTheme.secondaryText);
    final primary = context.resolve(MihrabTheme.text);

    // Place, zone and Hijri date. Source and saved date live in the source
    // note at the bottom of the page.
    final place = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tapping the location opens the location selection screen.
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, MihrabTheme.touchTarget),
          alignment: AlignmentDirectional.centerStart,
          onPressed: () => context.push('/location'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MihrabIcon(MihrabGlyph.location, color: MihrabTheme.accent),
              const SizedBox(width: MihrabTheme.space8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Long names wrap to two lines, then ellipsize.
                    Text(
                      location.headerTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: MihrabTheme.body.copyWith(
                        color: primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                      ),
                    ),
                    // Zone and mode on a single compact line.
                    Text(
                      location.headerSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MihrabTheme.detail.copyWith(color: secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (snapshot != null)
          _HijriLines(
            hijri: ref.watch(displayHijriProvider(snapshot.date)),
            authority: timetable?.authority,
          ),
      ],
    );

    // Very large text: stack the dial under the text instead of squeezing.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.6) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [place, const ConnectedQiblaCompass()],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: place),
        const SizedBox(width: MihrabTheme.space8),
        // The compact Qibla dial.
        const ConnectedQiblaCompass(),
      ],
    );
  }
}

// Hijri date: romanized, then Jawi (right to left). An official date is shown
// plainly; a calculated one carries "≈" and a "Calculated" marker. With
// neither, one subtle line explains why.
class _HijriLines extends StatelessWidget {
  const _HijriLines({required this.hijri, required this.authority});

  final DisplayHijri? hijri;
  final String? authority;

  @override
  Widget build(BuildContext context) {
    final style = MihrabTheme.detail.copyWith(
      color: context.resolve(MihrabTheme.secondaryText),
    );
    final shown = hijri;
    if (shown == null) {
      final source = authority;
      return Text(
        source == null
            ? context.l10n.headerHijriUnavailable
            : context.l10n.headerHijriUnavailableSource(source),
        style: style,
      );
    }
    final date = shown.date;
    final romanized = formatHijriRomanized(
      date,
      suffix: context.l10n.hijriYearSuffix,
    );
    final line = Padding(
      // Line up with the text beside the location icon.
      padding: const EdgeInsetsDirectional.only(start: 28),
      // Romanized and Jawi share one line; Jawi wraps below on narrow screens.
      child: Wrap(
        spacing: MihrabTheme.space8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            shown.official
                ? romanized
                : '≈ $romanized · ${context.l10n.hijriCalculatedMarker}',
            style: style,
          ),
          Text(
            // The ≈ sits inside the RTL run, so it shows at the visual start.
            shown.official
                ? formatHijriJawi(date)
                : '≈ ${formatHijriJawi(date)}',
            textDirection: TextDirection.rtl,
            locale: const Locale('ar'),
            // Extra line height so Arabic marks are not clipped.
            style: style.copyWith(height: 1.5),
          ),
        ],
      ),
    );
    // Explain a calculated date to screen readers instead of reading symbols.
    return shown.official
        ? line
        : Semantics(
            label: context.l10n.hijriCalculatedSemantics(romanized),
            excludeSemantics: true,
            child: line,
          );
  }
}

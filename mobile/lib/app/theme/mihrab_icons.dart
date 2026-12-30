import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:hugeicons/styles/stroke_rounded.dart';

import 'mihrab_theme.dart';

// Screens ask for a meaning, so icon artwork and sizes stay in one place.
enum MihrabGlyph {
  location(HugeIconsStrokeRounded.location01, MihrabTheme.iconRow),
  calendar(HugeIconsStrokeRounded.calendar03, MihrabTheme.iconIndicator),
  previous(HugeIconsStrokeRounded.arrowLeft01, MihrabTheme.iconIndicator),
  next(HugeIconsStrokeRounded.arrowRight01, MihrabTheme.iconIndicator),
  fajr(HugeIconsStrokeRounded.sunrise, MihrabTheme.iconRow),
  dhuhr(HugeIconsStrokeRounded.sun01, MihrabTheme.iconRow),
  asr(HugeIconsStrokeRounded.sunCloud02, MihrabTheme.iconRow),
  maghrib(HugeIconsStrokeRounded.sunset, MihrabTheme.iconRow),
  isha(HugeIconsStrokeRounded.moon02, MihrabTheme.iconRow),
  additionalTimes(HugeIconsStrokeRounded.clock01, MihrabTheme.iconRow),
  qibla(HugeIconsStrokeRounded.kaaba01, MihrabTheme.iconFeature),
  qiblaNeedle(HugeIconsStrokeRounded.arrowUp02, MihrabTheme.iconFeature),
  quran(HugeIconsStrokeRounded.quran01, MihrabTheme.iconFeature),
  worshipJournal(HugeIconsStrokeRounded.bookOpen01, MihrabTheme.iconFeature),
  map(HugeIconsStrokeRounded.maps, MihrabTheme.iconFeature),
  mosqueResults(HugeIconsStrokeRounded.mosqueLocation, MihrabTheme.iconRow),
  appearance(HugeIconsStrokeRounded.contrast, MihrabTheme.iconRow),
  notifications(HugeIconsStrokeRounded.notification02, MihrabTheme.iconRow),
  language(HugeIconsStrokeRounded.languageSquare, MihrabTheme.iconRow),
  timeFormat(HugeIconsStrokeRounded.clock05, MihrabTheme.iconRow),
  haptics(HugeIconsStrokeRounded.vibrate, MihrabTheme.iconRow),
  liveActivity(HugeIconsStrokeRounded.smartPhone01, MihrabTheme.iconRow),
  about(HugeIconsStrokeRounded.informationCircle, MihrabTheme.iconRow),
  layoutGrid(HugeIconsStrokeRounded.gridView, MihrabTheme.iconRow),
  layoutList(HugeIconsStrokeRounded.listView, MihrabTheme.iconRow),
  add(HugeIconsStrokeRounded.plusSign, MihrabTheme.iconRow),
  reversal(HugeIconsStrokeRounded.arrowTurnBackward, MihrabTheme.iconRow),
  notFasted(HugeIconsStrokeRounded.cancelCircle, MihrabTheme.iconRow),
  selected(HugeIconsStrokeRounded.tick01, MihrabTheme.iconIndicator),
  collapse(HugeIconsStrokeRounded.arrowUp01, MihrabTheme.iconIndicator),
  expand(HugeIconsStrokeRounded.arrowDown01, MihrabTheme.iconIndicator),
  statusOk(HugeIconsStrokeRounded.checkmarkCircle02, MihrabTheme.iconIndicator),
  statusWarning(HugeIconsStrokeRounded.alertCircle, MihrabTheme.iconIndicator),
  statusError(HugeIconsStrokeRounded.alertCircle, MihrabTheme.iconFeature),
  settings(
    HugeIconsStrokeRounded.settings02,
    MihrabTheme.iconToolbar,
    nativeAsset: 'mihrab-settings',
  ),
  prayerTab(
    HugeIconsStrokeRounded.clock01,
    MihrabTheme.iconNavigation,
    nativeAsset: 'mihrab-prayer',
  ),
  nearbyTab(
    HugeIconsStrokeRounded.location01,
    MihrabTheme.iconNavigation,
    nativeAsset: 'mihrab-nearby',
  ),
  // The native bar tries an SF Symbol name first, so no new asset is needed.
  trackerTab(
    HugeIconsStrokeRounded.taskDone01,
    MihrabTheme.iconNavigation,
    nativeAsset: 'checklist',
  );

  const MihrabGlyph(this.artwork, this.size, {this.nativeAsset});

  final List<List<dynamic>> artwork;
  final double size;

  // UIKit loads these copies from the iOS asset catalog.
  final String? nativeAsset;
}

// The surrounding text or button names each icon for VoiceOver.
class MihrabIcon extends StatelessWidget {
  const MihrabIcon(this.glyph, {super.key, this.color});

  final MihrabGlyph glyph;
  final CupertinoDynamicColor? color;

  @override
  Widget build(BuildContext context) {
    // A tab's IconTheme supplies its selected or unselected color.
    final barTint = glyph.nativeAsset == null
        ? null
        : IconTheme.of(context).color;
    return ExcludeSemantics(
      child: HugeIcon(
        icon: glyph.artwork,
        size: glyph.size,
        strokeWidth: MihrabTheme.iconStroke,
        color:
            color?.resolveFrom(context) ??
            barTint ??
            context.resolve(MihrabTheme.secondaryText),
      ),
    );
  }
}

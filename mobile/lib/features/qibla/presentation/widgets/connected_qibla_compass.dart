import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/language_view_model.dart';
import '../../../prayer/presentation/widgets/qibla_compass.dart';
import '../viewmodels/qibla_view_model.dart';

// Turns the shared Qibla state into what the dial can honestly show.
QiblaReading readingFor(QiblaState state) {
  final bearing = state.bearing, heading = state.liveHeading;
  if (bearing == null) return const QiblaReading.unavailable();
  // No valid true heading: a static, labelled north-up pointer, never "live".
  return heading == null
      ? QiblaReading.northUp(bearing: bearing)
      : QiblaReading.available(bearing: bearing, deviceHeading: heading);
}

// The short status line for the full Qibla page. No degrees, ever.
String guideLabel(AppLocalizations strings, QiblaGuide guide) =>
    switch (guide) {
      QiblaGuide.aligned => strings.qiblaAligned,
      QiblaGuide.turnLeft => strings.qiblaTurnLeft,
      QiblaGuide.turnRight => strings.qiblaTurnRight,
      QiblaGuide.calibrate => strings.qiblaCalibrate,
      QiblaGuide.headingUnavailable => strings.qiblaHeadingUnavailable,
      QiblaGuide.northUpPreview => strings.qiblaNorthUpPreview,
      QiblaGuide.noDirection => strings.qiblaDirectionUnavailable,
    };

// The compact dial at the top of Prayer. Tapping opens the full compass.
class ConnectedQiblaCompass extends ConsumerWidget {
  const ConnectedQiblaCompass({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Localizations.localeOf(context); // rebuild on language change
    final state = ref.watch(qiblaViewModelProvider);
    final strings = context.l10n;
    final guide = state.guide;
    // At most one short word: nothing while live and still turning.
    final shortLabel = switch (guide) {
      QiblaGuide.aligned => strings.qiblaAligned,
      QiblaGuide.calibrate => strings.qiblaMiniCalibrate,
      QiblaGuide.noDirection => strings.qiblaNoDirection,
      QiblaGuide.headingUnavailable ||
      QiblaGuide.northUpPreview => strings.qiblaMiniNotLive,
      QiblaGuide.turnLeft || QiblaGuide.turnRight => null,
    };
    return QiblaCompass(
      reading: readingFor(state),
      // Read by VoiceOver only when there is no live needle.
      caption: state.bearing == null ? null : strings.qiblaNorthUpPreview,
      mini: true,
      aligned: guide == QiblaGuide.aligned,
      shortLabel: shortLabel,
      onOpen: () => context.push('/qibla'),
    );
  }
}

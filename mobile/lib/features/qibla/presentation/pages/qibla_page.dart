import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../prayer/presentation/widgets/qibla_compass.dart';
import '../viewmodels/qibla_view_model.dart';
import '../widgets/connected_qibla_compass.dart';

// Full-screen compass. It shares QiblaViewModel with the mini compass.
class QiblaPage extends ConsumerWidget {
  const QiblaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final state = ref.watch(qiblaViewModelProvider);
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final guide = state.guide;

    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      appBar: AdaptiveAppBar(title: strings.qiblaTitle, useNativeToolbar: true),
      body: FoundationPage(
        children: [
          Center(
            child: SizedBox.square(
              dimension: 280,
              // The dial is vector drawing, so scaling it up stays sharp.
              child: FittedBox(
                child: QiblaCompass(
                  reading: readingFor(state),
                  showCaption: false,
                  aligned: guide == QiblaGuide.aligned,
                ),
              ),
            ),
          ),
          const SizedBox(height: MihrabTheme.space16),
          // Live region so VoiceOver announces every state change.
          Semantics(
            liveRegion: true,
            child: Text(
              guideLabel(strings, guide),
              textAlign: TextAlign.center,
              style: MihrabTheme.heading.copyWith(
                color: context.resolve(MihrabTheme.text),
              ),
            ),
          ),
          const SizedBox(height: MihrabTheme.space20),
          for (final line in _notes(strings, state)) ...[
            Text(
              line,
              textAlign: TextAlign.center,
              style: MihrabTheme.detail.copyWith(color: secondary),
            ),
            const SizedBox(height: MihrabTheme.space8),
          ],
          if (state.locationStatus == QiblaLocationStatus.permissionDenied)
            CupertinoButton.filled(
              onPressed: () => ref
                  .read(qiblaViewModelProvider.notifier)
                  .refreshLocation(requestPermission: true),
              child: Text(strings.qiblaAllowLocation),
            ),
          if (_needsSettings(state) &&
              state.locationStatus != QiblaLocationStatus.permissionDenied)
            CupertinoButton.filled(
              onPressed: _openSettings,
              child: Text(strings.qiblaOpenSettings),
            ),
          const SizedBox(height: MihrabTheme.space12),
          Text(
            strings.qiblaGuideOnly,
            textAlign: TextAlign.center,
            style: MihrabTheme.detail.copyWith(color: secondary),
          ),
        ],
      ),
    );
  }
}

// Only iOS Settings can fix these, so offer a direct shortcut.
bool _needsSettings(QiblaState state) =>
    state.locationStatus == QiblaLocationStatus.permissionRestricted ||
    state.locationStatus == QiblaLocationStatus.servicesDisabled ||
    state.headingStatus == QiblaHeadingStatus.permissionDenied;

Future<void> _openSettings() async {
  try {
    await launchUrl(Uri.parse('app-settings:'));
  } on Object {
    // Nothing else to do: the text above already explains the steps.
  }
}

// Honest status lines for location, heading availability and accuracy.
List<String> _notes(AppLocalizations strings, QiblaState state) {
  final notes = <String>[
    switch (state.locationStatus) {
      QiblaLocationStatus.locating => strings.qiblaLocating,
      QiblaLocationStatus.ready => '',
      QiblaLocationStatus.permissionDenied => strings.qiblaPermissionDenied,
      QiblaLocationStatus.permissionRestricted =>
        strings.qiblaPermissionRestricted,
      QiblaLocationStatus.servicesDisabled => strings.qiblaServicesDisabled,
      QiblaLocationStatus.unavailable => strings.qiblaPositionUnavailable,
    },
    if (state.isApproximate && state.bearing != null) strings.qiblaApproximate,
    switch (state.headingStatus) {
      QiblaHeadingStatus.starting => '',
      QiblaHeadingStatus.live => switch (state.quality) {
        HeadingQuality.good => strings.qiblaAccuracyGood,
        HeadingQuality.fair => strings.qiblaAccuracyFair,
        HeadingQuality.poor => strings.qiblaAccuracyPoor,
        null => '',
      },
      QiblaHeadingStatus.unavailable => strings.qiblaNoCompass,
      QiblaHeadingStatus.invalid => strings.qiblaHeadingInvalid,
      QiblaHeadingStatus.permissionDenied => strings.qiblaCompassNeedsLocation,
    },
  ];
  return notes.where((line) => line.isNotEmpty).toList();
}

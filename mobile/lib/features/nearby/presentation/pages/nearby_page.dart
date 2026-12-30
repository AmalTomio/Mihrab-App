import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show PlatformInfo;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../viewmodels/nearby_view_model.dart';
import '../widgets/nearby_results.dart';

// Nearby tab: explains location use, then shows results from the view model.
class NearbyPage extends ConsumerWidget {
  const NearbyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(nearbyViewModelProvider);
    final viewModel = ref.read(nearbyViewModelProvider.notifier);
    final floating = PlatformInfo.isIOS26OrHigher();
    final busy =
        state.phase == NearbyPhase.locating ||
        state.phase == NearbyPhase.searching;
    final result = state.result;

    // Keep earlier results visible while a retry runs or fails.
    if (result != null && result.places.isNotEmpty) {
      return NearbyResults(
        result: result,
        isPrecise: state.isPrecise,
        hasFloatingTabBar: floating,
        banner: busy || state.phase == NearbyPhase.problem
            ? _Message(state: state, onRetry: viewModel.search, compact: true)
            : null,
      );
    }

    return FoundationPage(
      hasFloatingTabBar: floating,
      children: [_Message(state: state, onRetry: viewModel.search)],
    );
  }
}

// Idle, loading, empty and problem states share one compact card.
class _Message extends StatelessWidget {
  const _Message({
    required this.state,
    required this.onRetry,
    this.compact = false,
  });

  final NearbyState state;
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final busy =
        state.phase == NearbyPhase.locating ||
        state.phase == NearbyPhase.searching;
    final strings = context.l10n;
    final (title, body, action) = switch (state.phase) {
      NearbyPhase.locating => (strings.nearbyLocating, null, null),
      NearbyPhase.searching => (strings.nearbySearching, null, null),
      NearbyPhase.empty => (
        strings.nearbyEmptyTitle,
        strings.nearbyEmptyBody,
        strings.nearbySearchAgain,
      ),
      NearbyPhase.problem => _problemText(strings, state.problem!),
      _ => (
        strings.nearbyIdleTitle,
        strings.nearbyIdleBody,
        strings.nearbySearch,
      ),
    };
    final isProblem = state.phase == NearbyPhase.problem;
    return FoundationGroup(
      color: isProblem ? MihrabTheme.accentSurface : MihrabTheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(MihrabTheme.space16),
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (busy)
                    const CupertinoActivityIndicator()
                  else
                    MihrabIcon(
                      isProblem
                          ? MihrabGlyph.statusWarning
                          : MihrabGlyph.mosqueResults,
                      color: isProblem
                          ? MihrabTheme.warning
                          : MihrabTheme.accent,
                    ),
                  const SizedBox(width: MihrabTheme.space12),
                  Expanded(
                    child: Text(
                      title,
                      style: MihrabTheme.heading.copyWith(
                        color: context.resolve(MihrabTheme.text),
                      ),
                    ),
                  ),
                ],
              ),
              if (body != null && !compact) ...[
                const SizedBox(height: MihrabTheme.space8),
                Text(
                  body,
                  style: MihrabTheme.detail.copyWith(
                    color: context.resolve(MihrabTheme.secondaryText),
                  ),
                ),
              ],
              if (action != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CupertinoButton(
                    minimumSize: const Size.square(MihrabTheme.touchTarget),
                    padding: EdgeInsets.zero,
                    onPressed: onRetry,
                    child: Text(action),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Title, explanation and button label for each failure.
(String, String, String) _problemText(
  AppLocalizations strings,
  NearbyProblem problem,
) => switch (problem) {
  NearbyProblem.permissionDenied => (
    strings.nearbyPermissionDeniedTitle,
    strings.nearbyPermissionDeniedBody,
    strings.commonTryAgain,
  ),
  NearbyProblem.permissionDeniedForever => (
    strings.nearbyForeverTitle,
    strings.nearbyForeverBody,
    strings.commonTryAgain,
  ),
  NearbyProblem.servicesDisabled => (
    strings.nearbyServicesTitle,
    strings.nearbyServicesBody,
    strings.commonTryAgain,
  ),
  NearbyProblem.locationTimeout => (
    strings.nearbyTimeoutTitle,
    strings.nearbyTimeoutBody,
    strings.commonTryAgain,
  ),
  NearbyProblem.locationUnavailable => (
    strings.nearbyUnavailableTitle,
    strings.nearbyUnavailableBody,
    strings.commonTryAgain,
  ),
  NearbyProblem.offline => (
    strings.nearbyOfflineTitle,
    strings.nearbyOfflineBody,
    strings.commonRetry,
  ),
  NearbyProblem.unavailable => (
    strings.nearbyBusyTitle,
    strings.nearbyBusyBody,
    strings.commonRetry,
  ),
  NearbyProblem.invalidResponse => (
    strings.nearbyInvalidTitle,
    strings.nearbyInvalidBody,
    strings.commonRetry,
  ),
};

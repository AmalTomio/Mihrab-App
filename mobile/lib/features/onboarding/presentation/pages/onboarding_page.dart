import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../location/presentation/location_labels.dart';
import '../../../location/presentation/viewmodels/location_view_model.dart';
import '../../../settings/presentation/viewmodels/appearance_view_model.dart';
import '../../../settings/presentation/widgets/settings_tiles.dart';
import '../viewmodels/onboarding_view_model.dart';
import '../widgets/onboarding_stepper.dart';

// First launch only: welcome + language, location, appearance. Every step can
// be skipped, and nothing is requested before the person chooses it. This flow
// never asks for notification permission (reminders live on the Prayer page).
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  static const _steps = 3;
  int _step = 0;
  // True once the person tapped "Use automatic location".
  bool _triedLocation = false;
  // Which way the slide transition moves.
  bool _forward = true;
  // True when saving the appearance choice failed.
  bool _appearanceFailed = false;

  // Saves the appearance and shows a note if storage fails.
  Future<void> _selectAppearance(AppearancePreference value) async {
    setState(() => _appearanceFailed = false);
    try {
      await ref.read(appearanceViewModelProvider.notifier).select(value);
    } on Object {
      if (mounted) setState(() => _appearanceFailed = true);
    }
  }

  // Only iOS Settings can undo a denied permission, so offer a shortcut.
  Future<void> _openSettings() async {
    try {
      await launchUrl(Uri.parse('app-settings:'));
    } on Object {
      // The text above already explains the steps.
    }
  }

  // Marks onboarding as done for good, then opens the app.
  Future<void> _finish() async {
    await ref.read(onboardingCompleteProvider.notifier).complete();
    if (mounted) context.go('/prayer');
  }

  Future<void> _useAutomatic() async {
    setState(() => _triedLocation = true);
    await ref.read(locationViewModelProvider.notifier).useAutomatic();
  }

  void _go(int delta) => setState(() {
    _forward = delta > 0;
    _step = (_step + delta).clamp(0, _steps - 1);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final large = isLargeText(context);
    final accent = context.resolve(MihrabTheme.accent);
    final last = _step == _steps - 1;
    final names = [l10n.stepWelcome, l10n.stepLocation, l10n.stepAppearance];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final location = ref.watch(locationViewModelProvider).value;
    // On the Location step the main action is the recommended automatic
    // location. Once it was tried, the main action simply continues.
    final locationPending = _step == 1 && !_triedLocation;

    // The accent tints Skip, Back and the buttons (not the default iOS blue).
    return CupertinoTheme(
      data: CupertinoTheme.of(context).copyWith(primaryColor: accent),
      child: CupertinoPageScaffold(
        backgroundColor: context.resolve(MihrabTheme.background),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MihrabTheme.space8,
                  0,
                  MihrabTheme.space8,
                  0,
                ),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: MihrabTheme.touchTarget,
                      child: _step == 0
                          ? null
                          : Semantics(
                              button: true,
                              label: l10n.onboardingBack,
                              child: CupertinoButton(
                                minimumSize: const Size.square(
                                  MihrabTheme.touchTarget,
                                ),
                                padding: EdgeInsets.zero,
                                onPressed: () => _go(-1),
                                child: const MihrabIcon(
                                  MihrabGlyph.previous,
                                  color: MihrabTheme.accent,
                                ),
                              ),
                            ),
                    ),
                    Expanded(
                      child: OnboardingStepper(
                        step: _step,
                        total: _steps,
                        stepName: names[_step],
                      ),
                    ),
                    CupertinoButton(
                      minimumSize: const Size(
                        MihrabTheme.touchTarget,
                        MihrabTheme.touchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: MihrabTheme.space12,
                      ),
                      onPressed: _finish,
                      child: Text(l10n.onboardingSkip),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(_forward ? 0.08 : -0.08, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: FoundationPage(
                    key: ValueKey(_step),
                    children: [
                      switch (_step) {
                        0 => _welcome(l10n, secondary),
                        1 => _location(l10n, secondary),
                        _ => _appearance(l10n, secondary),
                      },
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  MihrabTheme.space20,
                  MihrabTheme.space8,
                  MihrabTheme.space20,
                  MihrabTheme.space8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        minimumSize: const Size.fromHeight(
                          MihrabTheme.touchTarget,
                        ),
                        onPressed: locationPending
                            ? (location?.isLocating == true
                                  ? null
                                  : _useAutomatic)
                            : last
                            ? _finish
                            : () => _go(1),
                        child: Text(
                          locationPending
                              ? l10n.onboardingLocationAuto
                              : last
                              ? l10n.onboardingStart
                              : l10n.onboardingContinue,
                          // Page colour on the accent keeps contrast in both modes.
                          style: TextStyle(
                            color: context.resolve(MihrabTheme.background),
                          ),
                        ),
                      ),
                    ),
                    if (_step == 1) ...[
                      if (_locationBlocked(location))
                        _smallAction(
                          l10n.onboardingOpenSettings,
                          _openSettings,
                        ),
                      _locationLinks(l10n, large, locationPending),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // True when only iOS Settings (or a manual choice) can fix location.
  bool _locationBlocked(PrayerLocationState? location) {
    final issue = location?.issue;
    return issue == PrayerLocationIssue.permissionDenied ||
        issue == PrayerLocationIssue.permissionRestricted ||
        issue == PrayerLocationIssue.servicesDisabled;
  }

  // A quiet text button with a 44 point target.
  Widget _smallAction(String label, VoidCallback onPressed) {
    return CupertinoButton(
      minimumSize: const Size(MihrabTheme.touchTarget, MihrabTheme.touchTarget),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
  }

  // Manual choice (and "Not now" before trying). Stacks at large text.
  Widget _locationLinks(AppLocalizations l10n, bool large, bool pending) {
    final manual = _smallAction(
      l10n.onboardingLocationManual,
      () => context.push('/location'),
    );
    final later = pending
        ? _smallAction(l10n.onboardingNotNow, () => _go(1))
        : null;
    if (large) {
      return Column(children: [manual, ?later]);
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: manual),
        if (later != null) Flexible(child: later),
      ],
    );
  }

  // Icon tile, large title and subtitle shared by every step. Colours come
  // from the theme so Light, Dark and System all stay readable.
  Widget _intro(
    BuildContext context,
    MihrabGlyph glyph,
    String title,
    String body,
    Color secondary,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.resolve(MihrabTheme.accentSurface),
            borderRadius: BorderRadius.circular(12),
          ),
          child: MihrabIcon(glyph, color: MihrabTheme.accent),
        ),
        const SizedBox(height: MihrabTheme.space16),
        Semantics(
          header: true,
          child: Text(
            title,
            style: MihrabTheme.title.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: context.resolve(MihrabTheme.text),
            ),
          ),
        ),
        const SizedBox(height: MihrabTheme.space8),
        Text(body, style: MihrabTheme.body.copyWith(color: secondary)),
        const SizedBox(height: MihrabTheme.space20),
      ],
    );
  }

  // Logo tile, name, tagline and the language choice.
  Widget _welcome(AppLocalizations l10n, Color secondary) {
    final language =
        ref.watch(languageViewModelProvider).value ?? AppLanguage.en;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: MihrabTheme.space8),
        Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.resolve(MihrabTheme.accentSurface),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const MihrabIcon(
              MihrabGlyph.qibla,
              color: MihrabTheme.accent,
            ),
          ),
        ),
        const SizedBox(height: MihrabTheme.space16),
        Semantics(
          header: true,
          child: Text(
            l10n.welcomeTitle,
            textAlign: TextAlign.center,
            style: MihrabTheme.title.copyWith(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: context.resolve(MihrabTheme.text),
            ),
          ),
        ),
        const SizedBox(height: MihrabTheme.space4),
        Text(
          l10n.welcomeTagline,
          textAlign: TextAlign.center,
          style: MihrabTheme.body.copyWith(
            fontWeight: FontWeight.w600,
            color: context.resolve(MihrabTheme.accent),
          ),
        ),
        const SizedBox(height: MihrabTheme.space8),
        Text(
          l10n.welcomeBody,
          textAlign: TextAlign.center,
          style: MihrabTheme.body.copyWith(color: secondary),
        ),
        const SizedBox(height: MihrabTheme.space24),
        SettingsCard(
          children: [
            SettingsChoiceTile<AppLanguage>(
              icon: MihrabGlyph.language,
              title: l10n.settingsLanguage,
              values: AppLanguage.values,
              current: language,
              labelOf: (value) => value.nativeName,
              onSelect: (value) =>
                  ref.read(languageViewModelProvider.notifier).select(value),
            ),
          ],
        ),
        const SizedBox(height: MihrabTheme.space16),
        Text(
          l10n.welcomePrivacy,
          textAlign: TextAlign.center,
          style: MihrabTheme.detail.copyWith(color: secondary),
        ),
      ],
    );
  }

  Widget _location(AppLocalizations l10n, Color secondary) {
    final location = ref.watch(locationViewModelProvider).value;
    final issue = location?.issue;
    final String? status;
    if (location == null || (!_triedLocation && issue == null)) {
      status = null;
    } else if (location.isLocating) {
      status = l10n.onboardingLocationWorking;
    } else if (location.selection != null && !location.isLastConfirmed) {
      status = l10n.onboardingLocationDone(location.name);
    } else if (issue == PrayerLocationIssue.permissionDenied ||
        issue == PrayerLocationIssue.permissionRestricted ||
        issue == PrayerLocationIssue.servicesDisabled) {
      status = l10n.onboardingLocationDenied;
    } else if (issue == PrayerLocationIssue.unsupported) {
      status = issue!.message;
    } else if (_triedLocation && issue != null) {
      status = l10n.onboardingLocationFailed;
    } else {
      status = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _intro(
          context,
          MihrabGlyph.location,
          l10n.onboardingLocationTitle,
          l10n.onboardingLocationBody,
          secondary,
        ),
        if (status != null)
          Semantics(
            liveRegion: true,
            child: Text(
              status,
              style: MihrabTheme.detail.copyWith(color: secondary),
            ),
          ),
      ],
    );
  }

  Widget _appearance(AppLocalizations l10n, Color secondary) {
    final current =
        ref.watch(appearanceViewModelProvider).value ??
        AppearancePreference.system;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _intro(
          context,
          MihrabGlyph.appearance,
          l10n.onboardingAppearanceTitle,
          l10n.onboardingAppearanceBody,
          secondary,
        ),
        SettingsCard(
          children: [
            SettingsChoiceTile<AppearancePreference>(
              icon: MihrabGlyph.appearance,
              title: l10n.settingsAppearance,
              values: AppearancePreference.values,
              current: current,
              labelOf: (value) => switch (value) {
                AppearancePreference.system => l10n.appearanceSystem,
                AppearancePreference.light => l10n.appearanceLight,
                AppearancePreference.dark => l10n.appearanceDark,
              },
              onSelect: _selectAppearance,
            ),
          ],
        ),
        if (_appearanceFailed) ...[
          const SizedBox(height: MihrabTheme.space12),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.appearanceSaveFailed,
              style: MihrabTheme.detail.copyWith(color: secondary),
            ),
          ),
        ],
      ],
    );
  }
}

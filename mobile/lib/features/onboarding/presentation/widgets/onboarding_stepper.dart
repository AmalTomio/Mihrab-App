import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';

// A row of capsules: finished and current steps are filled with the accent,
// later steps are muted. It reads as ONE VoiceOver item ("Step 1 of 3, Welcome").
class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    super.key,
    required this.step,
    required this.total,
    required this.stepName,
  });

  // Zero-based index of the current step.
  final int step;
  final int total;
  final String stepName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = context.resolve(MihrabTheme.accent);
    final muted = context.resolve(MihrabTheme.divider);
    // Reduce Motion: change the fill at once instead of animating it.
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    return Semantics(
      label: l10n.onboardingStepSemantics(step + 1, total, stepName),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: MihrabTheme.space4),
            Flexible(
              child: AnimatedContainer(
                width: 28,
                key: ValueKey('onboarding-segment-$i'),
                duration: duration,
                height: 6,
                decoration: BoxDecoration(
                  color: i <= step ? accent : muted,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

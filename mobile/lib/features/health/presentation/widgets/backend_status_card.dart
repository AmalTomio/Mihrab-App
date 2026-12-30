import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../viewmodels/health_view_model.dart';

// This widget displays whether our backend and database are working.
// ConsumerWidget allows us to listen to Riverpod providers.
class BackendStatusCard extends ConsumerWidget {
  const BackendStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the ViewModel so the screen updates when information changes.
    final healthState = ref.watch(healthViewModelProvider);

    return FoundationGroup(
      child: Padding(
        padding: const EdgeInsets.all(MihrabTheme.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Display the title of our diagnostic card.
            Semantics(
              container: true,
              header: true,
              child: Text(
                context.l10n.debugSystemStatus,
                style: MihrabTheme.heading,
              ),
            ),

            const SizedBox(height: MihrabTheme.space16),

            // Show different widgets depending on the network result.
            healthState.when(
              // Keep the last result in place while a refresh is running.
              // The application is still waiting for an answer.
              loading: () => Center(
                child: Semantics(
                  label: context.l10n.debugChecking,
                  liveRegion: true,
                  child: CupertinoActivityIndicator(
                    color: context.resolve(MihrabTheme.secondaryText),
                  ),
                ),
              ),

              // The backend sent us a valid answer.
              data: (result) => Column(
                children: [
                  // A valid health response means FastAPI is online.
                  _StatusRow(
                    label: context.l10n.debugBackend,
                    value: context.l10n.debugOnline,
                    isAvailable: true,
                  ),

                  const SizedBox(height: MihrabTheme.space12),

                  // Show whether PostgreSQL answered successfully.
                  _StatusRow(
                    label: context.l10n.debugDatabase,
                    value: result.isHealthy
                        ? context.l10n.debugConnected
                        : context.l10n.debugUnavailable,
                    isAvailable: result.isHealthy,
                  ),

                  const SizedBox(height: MihrabTheme.space12),

                  // Show the backend name and version.
                  Semantics(
                    container: true,
                    child: Text(
                      '${result.health.service} · v${result.health.version}',
                      style: MihrabTheme.detail.copyWith(
                        color: context.resolve(MihrabTheme.secondaryText),
                      ),
                    ),
                  ),

                  // Allow the user to perform a new health check.
                  CupertinoButton(
                    onPressed: healthState.isLoading
                        ? null
                        : () => ref.invalidate(healthViewModelProvider),
                    child: Text(
                      healthState.isLoading
                          ? context.l10n.debugRefreshing
                          : context.l10n.debugRefreshStatus,
                      style: TextStyle(
                        color: context.resolve(MihrabTheme.accent),
                      ),
                    ),
                  ),
                ],
              ),

              // Something prevented us from completing the health check.
              error: (error, stackTrace) => Column(
                children: [
                  const MihrabIcon(
                    MihrabGlyph.statusError,
                    color: MihrabTheme.error,
                  ),

                  const SizedBox(height: MihrabTheme.space8),

                  // Do not expose private technical error information.
                  Text(
                    context.l10n.debugCheckFailed,
                    textAlign: TextAlign.center,
                  ),

                  // Ask Riverpod to run the health check again.
                  CupertinoButton(
                    onPressed: healthState.isLoading
                        ? null
                        : () => ref.invalidate(healthViewModelProvider),
                    child: Text(
                      healthState.isLoading
                          ? context.l10n.debugRefreshing
                          : context.l10n.debugTryAgain,
                      style: TextStyle(
                        color: context.resolve(MihrabTheme.accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// A small reusable widget that displays one connection status.
// The underscore means this widget is private to this Dart file.
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.isAvailable,
  });

  final String label;
  final String value;
  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    // Use green for a working connection and orange for a problem.
    final color = isAvailable ? MihrabTheme.accent : MihrabTheme.warning;

    // At large text sizes the value moves under the label (no mid-word breaks).
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.6;
    final valueText = Text(
      value,
      textAlign: large ? TextAlign.start : TextAlign.end,
      style: TextStyle(
        color: context.resolve(color),
        fontWeight: FontWeight.w500,
      ),
    );
    if (large) {
      return Semantics(
        container: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MihrabIcon(
              isAvailable ? MihrabGlyph.statusOk : MihrabGlyph.statusWarning,
              color: color,
            ),
            const SizedBox(width: MihrabTheme.space8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(label), valueText],
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      child: Row(
        children: [
          // Choose an icon that matches the connection status.
          MihrabIcon(
            isAvailable ? MihrabGlyph.statusOk : MihrabGlyph.statusWarning,
            color: color,
          ),

          const SizedBox(width: MihrabTheme.space8),

          // Display the name of the service being checked.
          Expanded(child: Text(label)),

          // Let the status wrap when someone uses larger text.
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: context.resolve(color),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

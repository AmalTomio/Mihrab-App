import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:hugeicons/styles/stroke_rounded.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../settings/presentation/widgets/settings_tiles.dart';
import '../../../prayer/domain/prayer_models.dart';
import '../../../prayer/presentation/prayer_formatters.dart';
import '../viewmodels/journal_view_models.dart';

// A 44pt icon button with a spoken label.
class JournalIconButton extends StatelessWidget {
  const JournalIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final List<List<dynamic>> icon;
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
        pressedOpacity: MihrabTheme.pressedOpacity,
        onPressed: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.35 : 1,
          child: HugeIcon(
            icon: icon,
            size: MihrabTheme.iconRow,
            strokeWidth: MihrabTheme.iconStroke,
            color: context.resolve(MihrabTheme.accent),
          ),
        ),
      ),
    );
  }
}

// A text button with a 44pt target and a full spoken label.
class JournalTextButton extends StatelessWidget {
  const JournalTextButton({
    super.key,
    required this.text,
    required this.label,
    required this.onPressed,
  });

  final String text;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space8),
        minimumSize: const Size(
          MihrabTheme.touchTarget,
          MihrabTheme.touchTarget,
        ),
        onPressed: onPressed,
        child: Text(text, style: MihrabTheme.detail),
      ),
    );
  }
}

// Previous day, shown date, next day. The future cannot be recorded.
class JournalDateBar extends ConsumerWidget {
  const JournalDateBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(journalTodayProvider).date;
    final shown = ref.watch(shownJournalDateProvider);
    final notifier = ref.read(journalDateProvider.notifier);
    return Row(
      children: [
        JournalIconButton(
          label: context.l10n.commonPreviousDay,
          icon: HugeIconsStrokeRounded.arrowLeft01,
          onPressed: () => notifier.select(shown.addDays(-1)),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              shown == today
                  ? context.l10n.commonToday
                  : formatGregorian(shown),
              textAlign: TextAlign.center,
              style: MihrabTheme.body.copyWith(
                color: context.resolve(MihrabTheme.text),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (shown != today)
          JournalTextButton(
            text: context.l10n.commonToday,
            label: context.l10n.commonToday,
            onPressed: () => notifier.select(null),
          ),
        JournalIconButton(
          label: context.l10n.commonNextDay,
          icon: HugeIconsStrokeRounded.arrowRight01,
          onPressed: shown < today
              ? () => notifier.select(shown.addDays(1))
              : null,
        ),
      ],
    );
  }
}

// Small grey explanation text.
class JournalNote extends StatelessWidget {
  const JournalNote(this.text, {super.key, this.warning = false});

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space16),
      child: Semantics(
        liveRegion: warning,
        child: Text(
          text,
          style: MihrabTheme.detail.copyWith(
            color: context.resolve(
              warning ? MihrabTheme.warning : MihrabTheme.secondaryText,
            ),
          ),
        ),
      ),
    );
  }
}

// The icon for each prayer, reused from the shared glyph set.
const prayerGlyphs = {
  Prayer.fajr: MihrabGlyph.fajr,
  Prayer.dhuhr: MihrabGlyph.dhuhr,
  Prayer.asr: MihrabGlyph.asr,
  Prayer.maghrib: MihrabGlyph.maghrib,
  Prayer.isha: MihrabGlyph.isha,
};

// The green summary card at the top of each tracker tab (radius 14, like Settings).
class JournalSummaryCard extends StatelessWidget {
  const JournalSummaryCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.resolve(MihrabTheme.accentSurface),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MihrabTheme.space16),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

// Section heading plus one rounded card of rows, shared by all three tabs.
class JournalSection extends StatelessWidget {
  const JournalSection({
    super.key,
    required this.title,
    required this.children,
    this.footer,
  });

  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsHeading(title),
        SettingsCard(
          footer: footer == null ? null : Text(footer!),
          children: children,
        ),
      ],
    );
  }
}

// Progress as [total] capsules; [value] of them are filled. The text beside
// it carries the meaning, so the capsules are hidden from screen readers.
class JournalProgress extends StatelessWidget {
  const JournalProgress({super.key, required this.value, required this.total});

  final int value;
  final int total;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: MihrabTheme.space4),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: context.resolve(
                    i < value ? MihrabTheme.accent : MihrabTheme.divider,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// A round status indicator: filled green with a tick when [checked], an
// empty outline otherwise. Colour is never the only signal (tick vs empty).
class JournalCheckCircle extends StatelessWidget {
  const JournalCheckCircle({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final accent = context.resolve(MihrabTheme.accent);
    return ExcludeSemantics(
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? accent : null,
          border: checked
              ? null
              : Border.all(
                  color: context.resolve(MihrabTheme.secondaryText),
                  width: 1.5,
                ),
        ),
        child: checked
            ? const MihrabIcon(
                MihrabGlyph.selected,
                color: CupertinoDynamicColor.withBrightness(
                  color: CupertinoColors.white,
                  darkColor: Color(0xFF0F1A14),
                ),
              )
            : null,
      ),
    );
  }
}

// One tappable row with a single stateful check circle (daily prayers and
// fasting choices). The whole row is the 44pt+ target.
class JournalCheckRow extends StatelessWidget {
  const JournalCheckRow({
    super.key,
    required this.icon,
    required this.title,
    this.status,
    this.value,
    required this.checked,
    required this.onPressed,
    this.hint,
    this.singleChoice = false,
  });

  final MihrabGlyph icon;
  final String title;
  final String? status;

  // Optional figure shown before the circle (for example an outstanding count).
  final String? value;
  final bool checked;
  final VoidCallback? onPressed;
  final String? hint;

  // True for pick-one lists: a plain accent tick instead of the completion circle.
  final bool singleChoice;

  @override
  Widget build(BuildContext context) {
    final secondary = context.resolve(MihrabTheme.secondaryText);
    return Semantics(
      button: true,
      checked: singleChoice ? null : checked,
      selected: singleChoice ? checked : null,
      enabled: onPressed != null,
      label: title,
      value: status ?? value,
      hint: hint,
      excludeSemantics: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: 1,
        onPressed: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MihrabTheme.space16,
              MihrabTheme.space12,
              MihrabTheme.space16,
              MihrabTheme.space12,
            ),
            child: Row(
              children: [
                SettingsIconTile(icon),
                const SizedBox(width: MihrabTheme.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          color: context.resolve(MihrabTheme.text),
                        ),
                      ),
                      if (status case final text?)
                        Text(
                          text,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: checked
                                ? context.resolve(MihrabTheme.accent)
                                : secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (value case final text?) ...[
                  const SizedBox(width: MihrabTheme.space12),
                  Text(
                    text,
                    style: MihrabTheme.time.copyWith(
                      fontSize: 17,
                      color: secondary,
                    ),
                  ),
                ],
                const SizedBox(width: MihrabTheme.space12),
                if (!singleChoice)
                  JournalCheckCircle(checked: checked)
                else
                  SizedBox(
                    width: 28,
                    child: checked
                        ? const MihrabIcon(
                            MihrabGlyph.selected,
                            color: MihrabTheme.accent,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Calm placeholder for a list with nothing in it yet.
class JournalEmptyState extends StatelessWidget {
  const JournalEmptyState({super.key, required this.icon, required this.text});

  final MihrabGlyph icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MihrabTheme.space16,
        vertical: MihrabTheme.space24,
      ),
      child: Column(
        children: [
          SettingsIconTile(icon),
          const SizedBox(height: MihrabTheme.space8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: context.resolve(MihrabTheme.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}

// Asks before an action that cannot simply be repeated; true when confirmed.
Future<bool> confirmJournalAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final ok = await showCupertinoDialog<bool>(
    context: context,
    barrierLabel: context.l10n.commonCancel,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.commonCancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

// A full-width accent button. [filled] is the primary action (accent fill);
// otherwise the soft accent surface with accent text.
class JournalActionButton extends StatelessWidget {
  const JournalActionButton({
    super.key,
    required this.text,
    required this.filled,
    required this.onPressed,
  });

  final String text;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const onAccent = CupertinoDynamicColor.withBrightness(
      color: CupertinoColors.white,
      darkColor: Color(0xFF0F1A14),
    );
    return CupertinoButton(
      color: context.resolve(
        filled ? MihrabTheme.accent : MihrabTheme.accentSurface,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: MihrabTheme.space8,
        vertical: MihrabTheme.space12,
      ),
      minimumSize: const Size(0, MihrabTheme.touchTarget),
      borderRadius: BorderRadius.circular(12),
      onPressed: onPressed,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: context.resolve(filled ? onAccent : MihrabTheme.accent),
        ),
      ),
    );
  }
}

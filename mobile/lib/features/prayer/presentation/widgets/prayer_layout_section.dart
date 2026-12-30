import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../notifications/presentation/viewmodels/reminder_view_models.dart';
import '../../domain/dashboard_snapshot.dart';
import '../../domain/prayer_models.dart';
import '../prayer_formatters.dart';
import '../viewmodels/prayer_layout_view_model.dart';

// Icons for the five prayers (shared by the list and the grid).
const prayerGlyphs = {
  Prayer.fajr: MihrabGlyph.fajr,
  Prayer.dhuhr: MihrabGlyph.dhuhr,
  Prayer.asr: MihrabGlyph.asr,
  Prayer.maghrib: MihrabGlyph.maghrib,
  Prayer.isha: MihrabGlyph.isha,
};

// The current/next state of one prayer. List and grid both read it, so the
// "Now"/"Next" logic exists only once (it comes from the dashboard snapshot).
class PrayerStatus {
  PrayerStatus(BuildContext context, this.prayer, DashboardSnapshot? snapshot)
    : time = snapshot?.day?.timeOf(prayer),
      isCurrent = snapshot?.currentPrayer == prayer,
      isNext = snapshot?.nextPrayerOnToday == prayer {
    tag = isNext
        ? context.l10n.prayerTagNext
        : (isCurrent ? context.l10n.prayerTagNow : null);
  }

  final Prayer prayer;
  final Duration? time;
  final bool isCurrent;
  final bool isNext;
  late final String? tag;

  // Label for screen readers, only for the current or next prayer.
  String? semantics(BuildContext context) => isNext
      ? context.l10n.prayerSemanticsNext(prayer.label)
      : (isCurrent ? context.l10n.prayerSemanticsCurrent(prayer.label) : null);
}

// "Daily prayers" heading with the layout switch, then the list or grid.
// [listBody] is the existing owner-approved list, built by the page.
class PrayerLayoutSection extends ConsumerWidget {
  const PrayerLayoutSection({
    super.key,
    required this.snapshot,
    required this.use24Hour,
    required this.listBody,
  });

  final DashboardSnapshot? snapshot;
  final bool use24Hour;
  final Widget listBody;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout =
        ref.watch(prayerLayoutViewModelProvider).value ?? PrayerLayout.grid;
    final reminders = _remindersOn(ref);
    final stateText = reminders ? context.l10n.stateOn : context.l10n.stateOff;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: FoundationHeading(context.l10n.prayerDailyHeading)),
            // In the list the reminders live here; in the grid they are a tile.
            if (layout == PrayerLayout.list)
              _SmallButton(
                label: context.l10n.prayerRemindersSemantics(stateText),
                glyph: MihrabGlyph.notifications,
                selected: false,
                onPressed: () => context.push('/settings/reminders'),
              ),
            _SmallButton(
              label: context.l10n.prayerLayoutGrid,
              glyph: MihrabGlyph.layoutGrid,
              selected: layout == PrayerLayout.grid,
              onPressed: () => ref
                  .read(prayerLayoutViewModelProvider.notifier)
                  .select(PrayerLayout.grid),
            ),
            _SmallButton(
              label: context.l10n.prayerLayoutList,
              glyph: MihrabGlyph.layoutList,
              selected: layout == PrayerLayout.list,
              onPressed: () => ref
                  .read(prayerLayoutViewModelProvider.notifier)
                  .select(PrayerLayout.list),
            ),
          ],
        ),
        const SizedBox(height: MihrabTheme.space4),
        if (layout == PrayerLayout.list)
          listBody
        else
          _PrayerGrid(
            snapshot: snapshot,
            use24Hour: use24Hour,
            remindersOn: reminders,
          ),
      ],
    );
  }

  static bool _remindersOn(WidgetRef ref) => ref.watch(remindersActiveProvider);
}

// A 44 pt icon button; the selected one gets a soft accent background.
class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    required this.glyph,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final MihrabGlyph glyph;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(MihrabTheme.touchTarget),
        pressedOpacity: MihrabTheme.pressedOpacity,
        onPressed: onPressed,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? context.resolve(MihrabTheme.accentSurface) : null,
            borderRadius: BorderRadius.circular(MihrabTheme.radius),
          ),
          child: SizedBox.square(
            dimension: 36,
            child: Center(
              child: MihrabIcon(
                glyph,
                color: selected
                    ? MihrabTheme.accent
                    : MihrabTheme.secondaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Five prayer tiles plus a Reminders tile (never a sixth prayer).
class _PrayerGrid extends StatelessWidget {
  const _PrayerGrid({
    required this.snapshot,
    required this.use24Hour,
    required this.remindersOn,
  });

  final DashboardSnapshot? snapshot;
  final bool use24Hour;
  final bool remindersOn;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fewer columns for large text or narrow screens.
        final columns = scale > 1.6
            ? 1
            : (scale > 1.3 || constraints.maxWidth < 340 ? 2 : 3);
        final tiles = <Widget>[
          for (final prayer in Prayer.values)
            _PrayerTile(
              status: PrayerStatus(context, prayer, snapshot),
              use24Hour: use24Hour,
            ),
          _RemindersTile(on: remindersOn),
        ];
        const gap = MihrabTheme.space8;
        return Column(
          children: [
            for (var i = 0; i < tiles.length; i += columns) ...[
              if (i > 0) const SizedBox(height: gap),
              // IntrinsicHeight keeps tiles in a row the same height.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = 0; j < columns; j++) ...[
                      if (j > 0) const SizedBox(width: gap),
                      Expanded(
                        child: i + j < tiles.length
                            ? tiles[i + j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// Shared tile shell: rounded surface, accent surface when highlighted.
class _TileShell extends StatelessWidget {
  const _TileShell({required this.highlighted, required this.child});

  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.resolve(
          highlighted ? MihrabTheme.accentSurface : MihrabTheme.surface,
        ),
        borderRadius: BorderRadius.circular(MihrabTheme.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(MihrabTheme.space12),
        child: child,
      ),
    );
  }
}

class _PrayerTile extends StatelessWidget {
  const _PrayerTile({required this.status, required this.use24Hour});

  final PrayerStatus status;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    final accent = context.resolve(MihrabTheme.accent);
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final tag = status.tag;
    final time = status.time;
    final tile = _TileShell(
      highlighted: tag != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MihrabIcon(
                prayerGlyphs[status.prayer]!,
                color: tag == null
                    ? MihrabTheme.secondaryText
                    : MihrabTheme.accent,
              ),
              if (tag != null)
                Expanded(
                  child: Text(
                    tag,
                    textAlign: TextAlign.end,
                    style: MihrabTheme.detail.copyWith(color: accent),
                  ),
                ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space8),
          Text(
            status.prayer.label,
            style: MihrabTheme.detail.copyWith(
              color: context.resolve(MihrabTheme.text),
            ),
          ),
          time == null
              ? Text(
                  '—',
                  semanticsLabel: context.l10n.prayerTimeUnavailable,
                  style: MihrabTheme.time,
                )
              : Text(
                  formatSinceMidnight(time, use24Hour: use24Hour),
                  softWrap: false,
                  style: MihrabTheme.body.copyWith(
                    fontFeatures: MihrabTheme.time.fontFeatures,
                    color: tag == null ? null : accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          Text(
            context.l10n.prayerRakaat(status.prayer.rakaat),
            style: MihrabTheme.detail.copyWith(color: secondary),
          ),
        ],
      ),
    );
    final label = status.semantics(context);
    return label == null
        ? MergeSemantics(child: tile)
        : Semantics(
            label: label,
            child: MergeSemantics(child: tile),
          );
  }
}

// Opens the existing reminders page. Permission is asked only there.
class _RemindersTile extends StatelessWidget {
  const _RemindersTile({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final state = on ? context.l10n.stateOn : context.l10n.stateOff;
    return Semantics(
      button: true,
      label: context.l10n.prayerRemindersSemantics(state),
      excludeSemantics: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: MihrabTheme.pressedOpacity,
        onPressed: () => context.push('/settings/reminders'),
        child: SizedBox(
          width: double.infinity,
          child: _TileShell(
            highlighted: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const MihrabIcon(
                  MihrabGlyph.notifications,
                  color: MihrabTheme.accent,
                ),
                const SizedBox(height: MihrabTheme.space8),
                Text(
                  context.l10n.prayerRemindersTile,
                  style: MihrabTheme.detail.copyWith(
                    color: context.resolve(MihrabTheme.text),
                  ),
                ),
                Text(
                  state,
                  style: MihrabTheme.body.copyWith(
                    color: context.resolve(
                      on ? MihrabTheme.accent : MihrabTheme.secondaryText,
                    ),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

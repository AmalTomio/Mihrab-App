import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hugeicons/styles/stroke_rounded.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../settings/presentation/widgets/settings_tiles.dart';
import '../../../prayer/domain/calendar_date.dart';
import '../../../prayer/domain/prayer_models.dart';
import '../../../prayer/presentation/prayer_formatters.dart';
import '../../data/qada_repository.dart';
import '../../domain/journal_models.dart';
import '../viewmodels/journal_view_models.dart';
import 'journal_widgets.dart';

// The Qada ledger: outstanding totals, add/record with a stepper, history.
class QadaSection extends ConsumerStatefulWidget {
  const QadaSection({super.key});

  @override
  ConsumerState<QadaSection> createState() => _QadaSectionState();
}

class _QadaSectionState extends ConsumerState<QadaSection> {
  Prayer _prayer = Prayer.fajr;
  int _quantity = 1;
  String? _error;

  Future<void> _submit(
    Future<String?> Function(QadaViewModel model) action,
  ) async {
    final error = await action(ref.read(qadaProvider.notifier));
    if (mounted) setState(() => _error = error);
  }

  Future<void> _confirmReverse(QadaEntry entry) async {
    final ok = await confirmJournalAction(
      context,
      title: context.l10n.journalQadaReverseTitle,
      body: context.l10n.journalQadaReverseBody,
      confirmLabel: context.l10n.journalQadaReverse,
    );
    if (ok) await _submit((model) => model.reverse(entry.id));
  }

  @override
  Widget build(BuildContext context) {
    Localizations.localeOf(context); // rebuild on language change
    final state = ref.watch(qadaProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalSummaryCard(child: _total(context, state)),
        JournalSection(
          title: context.l10n.journalQadaHeading,
          footer: context.l10n.journalQadaNote,
          children: [
            for (final prayer in Prayer.values)
              Semantics(
                selected: prayer == _prayer,
                button: true,
                label: context.l10n.journalOutstandingSemantics(
                  prayer.label,
                  state?.outstanding[prayer] ?? 0,
                ),
                excludeSemantics: true,
                child: JournalCheckRow(
                  icon: prayerGlyphs[prayer]!,
                  title: prayer.label,
                  value: '${state?.outstanding[prayer] ?? 0}',
                  checked: prayer == _prayer,
                  singleChoice: true,
                  onPressed: () => setState(() {
                    _prayer = prayer;
                    _error = null;
                  }),
                ),
              ),
          ],
        ),
        SettingsHeading(context.l10n.journalQadaActionsHeading),
        SettingsCard(
          footer: _error == null
              ? null
              : Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: context.resolve(MihrabTheme.warning),
                    ),
                  ),
                ),
          children: [
            SettingsTile(
              icon: prayerGlyphs[_prayer]!,
              title: context.l10n.journalQadaQuantity,
              subtitle: _prayer.label,
              trailing: _Stepper(
                value: _quantity,
                onChanged: (v) => setState(() => _quantity = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(MihrabTheme.space16),
              // Two equal buttons side by side; stacked at large text sizes.
              child: Flex(
                direction: isLargeText(context)
                    ? Axis.vertical
                    : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isLargeText(context)
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  _equal(
                    context,
                    JournalActionButton(
                      text: context.l10n.journalQadaOwed,
                      filled: false,
                      onPressed: () =>
                          _submit((m) => m.addOwed(_prayer, _quantity)),
                    ),
                  ),
                  SizedBox(
                    width: MihrabTheme.space12,
                    height: MihrabTheme.space8,
                  ),
                  _equal(
                    context,
                    JournalActionButton(
                      text: context.l10n.journalQadaCompleted,
                      filled: true,
                      onPressed: () =>
                          _submit((m) => m.recordCompleted(_prayer, _quantity)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsHeading(context.l10n.journalQadaHistory),
        if (state == null || state.history.isEmpty)
          SettingsCard(
            children: [
              JournalEmptyState(
                icon: MihrabGlyph.additionalTimes,
                text: context.l10n.journalQadaHistoryEmpty,
              ),
            ],
          )
        else
          SettingsCard(
            children: [
              // Show the 50 newest rows; the ledger itself keeps everything.
              for (final entry in state.history.take(50)) _historyRow(entry),
            ],
          ),
      ],
    );
  }

  // Equal width in a row; natural height when stacked.
  Widget _equal(BuildContext context, Widget child) =>
      isLargeText(context) ? child : Expanded(child: child);

  // Total of all outstanding prayers (never negative: the ledger enforces it).
  Widget _total(BuildContext context, QadaState? state) {
    final total = state?.outstanding.values.fold(0, (sum, n) => sum + n) ?? 0;
    final secondary = context.resolve(MihrabTheme.secondaryText);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.journalQadaTotal,
          style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
        ),
        Text(
          '$total',
          style: MihrabTheme.title.copyWith(
            fontSize: 40,
            fontFeatures: MihrabTheme.time.fontFeatures,
            color: context.resolve(MihrabTheme.text),
          ),
        ),
        Text(
          total == 0
              ? context.l10n.journalQadaTotalNone
              : context.l10n.journalQadaTotalSummary(total),
          style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
        ),
      ],
    );
  }

  Widget _historyRow(QadaEntry entry) {
    final kind = switch (entry.kind) {
      QadaKind.owed => context.l10n.journalKindOwed,
      QadaKind.completed => context.l10n.journalKindCompleted,
      QadaKind.reversal => context.l10n.journalQadaReversal,
    };
    final local = entry.recordedAt.toLocal();
    final when = formatLongDate(
      CalendarDate(local.year, local.month, local.day),
    );
    return SettingsTile(
      icon: switch (entry.kind) {
        QadaKind.owed => MihrabGlyph.add,
        QadaKind.completed => MihrabGlyph.statusOk,
        QadaKind.reversal => MihrabGlyph.reversal,
      },
      title: '$kind ${entry.quantity} · ${entry.prayer.label}',
      subtitle: entry.reversedById != null
          ? '${context.l10n.journalQadaReversed} · $when'
          : when,
      trailing: entry.canReverse
          ? JournalTextButton(
              text: context.l10n.journalQadaReverse,
              label:
                  '${context.l10n.journalQadaReverse} $kind ${entry.quantity} ${entry.prayer.label}',
              onPressed: () => _confirmReverse(entry),
            )
          : null,
    );
  }
}

// Minus / value / plus with 44pt targets and a spoken value.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.journalQadaQuantity,
      value: '$value',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          JournalIconButton(
            label: context.l10n.journalQuantityDecrease,
            icon: HugeIconsStrokeRounded.minusSign,
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32),
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: MihrabTheme.body.copyWith(
                fontFeatures: MihrabTheme.time.fontFeatures,
                color: context.resolve(MihrabTheme.text),
              ),
            ),
          ),
          JournalIconButton(
            label: context.l10n.journalQuantityIncrease,
            icon: HugeIconsStrokeRounded.add01,
            onPressed: value < maxQadaQuantity
                ? () => onChanged(value + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

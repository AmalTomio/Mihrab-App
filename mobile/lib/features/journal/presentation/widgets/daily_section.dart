import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../prayer/domain/prayer_models.dart';
import '../../../prayer/presentation/prayer_formatters.dart';
import '../../../settings/presentation/widgets/settings_tiles.dart';
import '../viewmodels/journal_view_models.dart';
import 'journal_widgets.dart';

// Daily prayer records for the shown date. Nothing is recorded on its own.
class DailySection extends ConsumerWidget {
  const DailySection({super.key});

  // One tap records a prayer; removing a record asks first.
  Future<void> _onTap(
    BuildContext context,
    DailyJournalViewModel model,
    Prayer prayer,
    bool done,
  ) async {
    if (done) {
      final ok = await confirmJournalAction(
        context,
        title: context.l10n.journalUndoTitle,
        body: context.l10n.journalUndoBody(prayer.label),
        confirmLabel: context.l10n.journalUndoConfirm,
      );
      if (!ok) return;
    }
    await (done ? model.undo(prayer) : model.markCompleted(prayer));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dailyJournalProvider).value;
    final model = ref.read(dailyJournalProvider.notifier);
    Localizations.localeOf(context); // rebuild on language change
    final count = state?.completed.length ?? 0;
    final secondary = context.resolve(MihrabTheme.secondaryText);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JournalDateBar(),
        const SizedBox(height: MihrabTheme.space8),
        JournalSummaryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.journalDailyProgress(count),
                style: MihrabTheme.title.copyWith(
                  color: context.resolve(MihrabTheme.text),
                ),
              ),
              const SizedBox(height: MihrabTheme.space12),
              JournalProgress(value: count, total: Prayer.values.length),
              const SizedBox(height: MihrabTheme.space12),
              Text(
                context.l10n.journalDailySummaryHint,
                style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
              ),
            ],
          ),
        ),
        JournalSection(
          title: context.l10n.journalDailyHeading,
          footer: context.l10n.journalDailyNote,
          children: [
            for (final prayer in Prayer.values)
              JournalCheckRow(
                icon: prayerGlyphs[prayer]!,
                title: prayer.label,
                checked: state?.completed.containsKey(prayer) ?? false,
                status: (state?.completed.containsKey(prayer) ?? false)
                    ? context.l10n.journalStatusPrayed
                    : context.l10n.journalNotRecorded,
                hint: (state?.completed.containsKey(prayer) ?? false)
                    ? context.l10n.journalUndoHint
                    : context.l10n.journalMarkPrayedHint,
                onPressed: state == null
                    ? null
                    : () => _onTap(
                        context,
                        model,
                        prayer,
                        state.completed.containsKey(prayer),
                      ),
              ),
          ],
        ),
        SettingsHeading(context.l10n.journalRecentHeading),
        if (state == null || state.recent.isEmpty)
          SettingsCard(
            children: [
              JournalEmptyState(
                icon: MihrabGlyph.calendar,
                text: context.l10n.journalRecentEmpty,
              ),
            ],
          )
        else
          SettingsCard(
            children: [
              for (final (date, n) in state.recent)
                SettingsTile(
                  icon: MihrabGlyph.calendar,
                  title: formatGregorian(date),
                  value: context.l10n.journalDailyProgress(n),
                  onTap: () =>
                      ref.read(journalDateProvider.notifier).select(date),
                ),
            ],
          ),
      ],
    );
  }
}

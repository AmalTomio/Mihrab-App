import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../widgets/daily_section.dart';
import '../widgets/fasting_section.dart';
import '../widgets/qada_section.dart';

// The Tracker tab (Worship journal): Daily prayers, Qada ledger and Fasting in one screen.
class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  int _segment = 0;

  @override
  Widget build(BuildContext context) {
    final secondary = context.resolve(MihrabTheme.secondaryText);
    // The app shell supplies the title bar; this page is a primary tab.
    return FoundationPage(
      hasFloatingTabBar: PlatformInfo.isIOS26OrHigher(),
      children: [
        Semantics(
          label: context.l10n.journalSegmentsLabel,
          container: true,
          child: CupertinoSlidingSegmentedControl<int>(
            groupValue: _segment,
            children: {
              0: Text(context.l10n.journalSegmentDaily),
              1: Text(context.l10n.journalSegmentQada),
              2: Text(context.l10n.journalSegmentFasting),
            },
            onValueChanged: (value) {
              if (value != null) setState(() => _segment = value);
            },
          ),
        ),
        const SizedBox(height: MihrabTheme.space8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space16),
          child: Text(
            context.l10n.journalPrivacy,
            style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
          ),
        ),
        const SizedBox(height: MihrabTheme.space12),
        switch (_segment) {
          0 => const DailySection(),
          1 => const QadaSection(),
          _ => const FastingSection(),
        },
        // Keeps the last rows clear of the floating native tab bar.
        SizedBox(height: MediaQuery.paddingOf(context).bottom + 72),
      ],
    );
  }
}

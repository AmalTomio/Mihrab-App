import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../core/time/clock.dart';
import '../prayer_formatters.dart';

// The only widget that ticks every second. Keeping the timer here means the
// rest of the Prayer page does not rebuild once a second.
class PrayerCountdown extends ConsumerStatefulWidget {
  const PrayerCountdown({super.key, required this.target});

  // The exact instant of the next prayer.
  final DateTime target;

  @override
  ConsumerState<PrayerCountdown> createState() => _PrayerCountdownState();
}

class _PrayerCountdownState extends ConsumerState<PrayerCountdown> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = _compute();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(PrayerCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) _tick();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Recompute from the clock each time, so a missed tick never drifts.
  Duration _compute() => widget.target.difference(ref.read(clockProvider)());

  void _tick() => setState(() => _remaining = _compute());

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${context.l10n.prayerCountdown}  '),
          TextSpan(
            text: formatCountdown(_remaining),
            // VoiceOver hears minutes, not a number that changes every second.
            semanticsLabel: spokenCountdown(_remaining),
            style: MihrabTheme.time,
          ),
        ],
      ),
      style: MihrabTheme.detail.copyWith(
        color: context.resolve(MihrabTheme.secondaryText),
      ),
    );
  }
}

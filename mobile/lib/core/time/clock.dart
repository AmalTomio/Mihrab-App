import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

// The current instant. Tests replace this to control time.
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);

bool _timeZonesReady = false;

// Loads the IANA time zone database once (needed by the timezone package).
// The 'all' data is used because Asia/Kuala_Lumpur is an alias of
// Asia/Singapore in recent IANA releases and the smaller bundle omits aliases.
void ensureTimeZonesInitialized() {
  if (_timeZonesReady) return;
  tz_data.initializeTimeZones();
  _timeZonesReady = true;
}

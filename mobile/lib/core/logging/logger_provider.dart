import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talker_flutter/talker_flutter.dart';

// Create one shared logger for the whole application.
// A logger is like a notebook that records what our app is doing.
final loggerProvider = Provider<Talker>((ref) {
  return TalkerFlutter.init();
});

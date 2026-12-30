import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

// This is the first function that runs when Mihrab starts.
void main() {
  // Prepare Flutter before using any platform-related tools.
  WidgetsFlutterBinding.ensureInitialized();

  // Start the application inside Riverpod's ProviderScope.
  // ProviderScope gives our widgets access to shared providers.
  runApp(const ProviderScope(child: MihrabApp()));
}

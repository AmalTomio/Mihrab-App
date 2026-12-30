import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mihrab/core/database/app_database.dart';
import 'package:mihrab/core/l10n/language_view_model.dart';
import 'package:mihrab/features/notifications/domain/reminder_prefs.dart';
import 'package:mihrab/features/notifications/presentation/viewmodels/reminder_view_models.dart';
import 'package:mihrab/features/prayer/domain/prayer_models.dart';

import '../prayer/prayer_test_support.dart';
import 'reminders_test.dart' show FakeAdapter, FakePrefs;

class _CountingAdapter extends FakeAdapter {
  int initializeCalls = 0;
  @override
  Future<void> initialize(void Function(String? payload) onTap) async {
    initializeCalls++;
  }
}

class _SlowLanguage extends LanguageViewModel {
  _SlowLanguage(this.gate);
  final Completer<void> gate;
  @override
  Future<AppLanguage> build() async {
    await gate.future;
    return AppLanguage.ms;
  }
}

void main() {
  test('M1: reminders wait for the saved language before scheduling', () async {
    final gate = Completer<void>();
    final adapter = _CountingAdapter();
    final db = memoryDatabase();
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationAdapterProvider.overrideWithValue(adapter),
        reminderPreferencesProvider.overrideWithValue(
          FakePrefs()
            ..values['reminder_prefs'] = const ReminderPrefs(
              prayers: {Prayer.fajr},
            ).toJson(),
        ),
        languageViewModelProvider.overrideWith(() => _SlowLanguage(gate)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reminderSyncProvider, (_, _) {});
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    await settle();
    expect(adapter.initializeCalls, 0, reason: 'language still loading');
    gate.complete();
    await settle();
    expect(adapter.initializeCalls, greaterThan(0));
  });
}

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/language_view_model.dart';
import '../../prayer/domain/prayer_models.dart';
import '../domain/journal_models.dart';

// Largest quantity accepted in one operation (a sanity bound).
const maxQadaQuantity = 10000;

// The Qada ledger. It is separate from daily records: nothing here reads or
// changes them. Every operation runs in one transaction and is rolled back if
// the outstanding total would go below zero.
class QadaRepository {
  QadaRepository(this._db, this._clock);

  final AppDatabase _db;
  final DateTime Function() _clock;

  // Add prayers the user owes.
  Future<void> addOwed(
    Prayer prayer,
    int quantity,
    String timezone, {
    String? missedDate,
  }) => _append(
    prayer,
    QadaKind.owed,
    quantity,
    timezone,
    missedDate: missedDate,
  );

  // Record prayers made up. Refused when it exceeds what is outstanding.
  Future<void> recordCompleted(Prayer prayer, int quantity, String timezone) =>
      _append(prayer, QadaKind.completed, quantity, timezone);

  // Cancel one earlier row. A row can be reversed once; a reversal cannot be
  // reversed. Reversing an owed row is refused if that prayer was already
  // made up (the total would go negative).
  Future<void> reverse(int entryId, String timezone) {
    return _db.transaction(() async {
      final original = await (_db.select(
        _db.qadaPrayerTransactions,
      )..where((t) => t.id.equals(entryId))).getSingleOrNull();
      if (original == null) {
        throw JournalException(currentStrings.journalErrNotFound);
      }
      if (original.kind == QadaKind.reversal.name) {
        throw JournalException(currentStrings.journalErrReversalReverse);
      }
      final already = await (_db.select(
        _db.qadaPrayerTransactions,
      )..where((t) => t.reversalOfId.equals(entryId))).getSingleOrNull();
      if (already != null) {
        throw JournalException(currentStrings.journalErrAlreadyReversed);
      }
      await _db
          .into(_db.qadaPrayerTransactions)
          .insert(
            QadaPrayerTransactionsCompanion.insert(
              prayer: original.prayer,
              kind: QadaKind.reversal.name,
              quantity: original.quantity,
              recordedAt: _clock().toUtc(),
              timezone: timezone,
              reversalOfId: Value(entryId),
            ),
          );
      await _requireNotNegative(original.prayer);
    });
  }

  // Outstanding total for each prayer (zero when there is no history).
  Future<Map<Prayer, int>> outstanding() async {
    final entries = await history();
    return {for (final p in Prayer.values) p: _outstandingOf(entries, p)};
  }

  // Every ledger row, newest first, with the reversal link resolved.
  Future<List<QadaEntry>> history() async {
    final rows = await (_db.select(
      _db.qadaPrayerTransactions,
    )..orderBy([(t) => OrderingTerm.desc(t.id)])).get();
    final reversedBy = {
      for (final r in rows)
        if (r.reversalOfId != null) r.reversalOfId!: r.id,
    };
    return [
      for (final r in rows)
        QadaEntry(
          id: r.id,
          prayer: Prayer.values.firstWhere((p) => p.name == r.prayer),
          kind: QadaKind.values.firstWhere((k) => k.name == r.kind),
          quantity: r.quantity,
          recordedAt: r.recordedAt.toUtc(),
          missedDate: r.missedDate,
          reversalOfId: r.reversalOfId,
          reversedById: reversedBy[r.id],
        ),
    ];
  }

  // Owed minus completed, ignoring rows that were reversed and the reversal
  // rows themselves (a reversal just removes its original from the sums).
  static int _outstandingOf(List<QadaEntry> entries, Prayer prayer) {
    var total = 0;
    for (final e in entries) {
      if (e.prayer != prayer || e.reversedById != null) continue;
      if (e.kind == QadaKind.owed) total += e.quantity;
      if (e.kind == QadaKind.completed) total -= e.quantity;
    }
    return total;
  }

  Future<void> _append(
    Prayer prayer,
    QadaKind kind,
    int quantity,
    String timezone, {
    String? missedDate,
  }) async {
    if (quantity < 1 || quantity > maxQadaQuantity) {
      throw JournalException(
        currentStrings.journalErrQuantity(maxQadaQuantity.toString()),
      );
    }
    await _db.transaction(() async {
      await _db
          .into(_db.qadaPrayerTransactions)
          .insert(
            QadaPrayerTransactionsCompanion.insert(
              prayer: prayer.name,
              kind: kind.name,
              quantity: quantity,
              recordedAt: _clock().toUtc(),
              timezone: timezone,
              missedDate: Value(missedDate),
            ),
          );
      await _requireNotNegative(prayer.name);
    });
  }

  // Runs inside the transaction: throwing here undoes the insert above.
  Future<void> _requireNotNegative(String prayerName) async {
    final prayer = Prayer.values.firstWhere((p) => p.name == prayerName);
    if (_outstandingOf(await history(), prayer) < 0) {
      throw JournalException(currentStrings.journalErrNegative);
    }
  }
}

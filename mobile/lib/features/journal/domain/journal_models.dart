import '../../prayer/domain/calendar_date.dart';
import '../../prayer/domain/prayer_models.dart';

// The local date the journal treats as "today", plus the time zone name that
// is stored with every record. It comes from the timetable time zone when a
// timetable is cached, otherwise from the device.
class JournalDay {
  const JournalDay(this.date, this.timezone);

  final CalendarDate date;
  final String timezone;
}

// What the user can record for a Qada transaction.
enum QadaKind { owed, completed, reversal }

// One line of the append-only Qada ledger.
class QadaEntry {
  const QadaEntry({
    required this.id,
    required this.prayer,
    required this.kind,
    required this.quantity,
    required this.recordedAt,
    this.missedDate,
    this.reversalOfId,
    this.reversedById,
  });

  final int id;
  final Prayer prayer;
  final QadaKind kind;
  final int quantity;
  final DateTime recordedAt;
  final String? missedDate;

  // For a reversal row: the row it cancels.
  final int? reversalOfId;

  // For an owed/completed row: the reversal row that cancelled it, if any.
  final int? reversedById;

  // Only an owed or completed row that is not yet reversed can be reversed.
  bool get canReverse => kind != QadaKind.reversal && reversedById == null;
}

// Why an operation was refused. The message is safe to show to the user.
class JournalException implements Exception {
  const JournalException(this.message);

  final String message;

  @override
  String toString() => message;
}

// What the user recorded for one fasting day. A date without an entry is
// "unrecorded"; Mihrab never guesses an obligation or a status.
enum FastingStatus { completed, notFasted, exempted }

class FastingEntry {
  const FastingEntry({
    required this.date,
    required this.status,
    required this.timezone,
    required this.updatedAt,
    this.hijri,
    this.calendarSource,
  });

  final CalendarDate date;
  final FastingStatus status;
  final String timezone;
  final DateTime updatedAt;

  // Official Hijri date at the time of recording, when the timetable had one.
  final HijriDate? hijri;
  final String? calendarSource;
}

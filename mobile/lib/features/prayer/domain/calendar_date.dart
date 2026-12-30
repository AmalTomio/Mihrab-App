// A plain calendar day (year, month, day) with no time zone attached.
// Prayer timetables are published per local day, so a simple value type is
// safer than DateTime, which silently mixes in the device time zone.
class CalendarDate implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  // Parse strictly "YYYY-MM-DD". Impossible dates such as 2027-02-29 fail.
  factory CalendarDate.parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) throw FormatException('Invalid date', text);
    final date = CalendarDate(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (!date.isValid) throw FormatException('Invalid date', text);
    return date;
  }

  // Dart rolls 2027-02-29 over to March 1, so a round trip detects bad days.
  bool get isValid {
    if (year < 1 || month < 1 || month > 12 || day < 1) return false;
    final check = DateTime.utc(year, month, day);
    return check.year == year && check.month == month && check.day == day;
  }

  // 1 = Monday ... 7 = Sunday.
  int get weekday => DateTime.utc(year, month, day).weekday;

  CalendarDate addDays(int days) {
    final moved = DateTime.utc(year, month, day + days);
    return CalendarDate(moved.year, moved.month, moved.day);
  }

  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  String get iso =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(CalendarDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(CalendarDate other) => compareTo(other) < 0;
  bool operator >(CalendarDate other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}

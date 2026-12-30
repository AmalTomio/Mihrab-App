import 'prayer_models.dart';

// Pure formatting of an official Hijri date for the Prayer header.
// The date itself always comes from the JAKIM timetable; nothing here
// calculates or estimates a date.

// Romanized Malay month names, the same in English and Malay.
const hijriMonthsRomanized = [
  'Muharam',
  'Safar',
  'Rabiulawal',
  'Rabiulakhir',
  'Jamadilawal',
  'Jamadilakhir',
  'Rejab',
  'Syaaban',
  'Ramadan',
  'Syawal',
  'Zulkaedah',
  'Zulhijah',
];

const hijriMonthsArabic = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

// "4 Rejab 1448 AH". The [suffix] is "AH" in English and "H" in Malay.
String formatHijriRomanized(HijriDate date, {required String suffix}) =>
    '${date.day} ${hijriMonthsRomanized[date.month - 1]} ${date.year} $suffix';

// "٤ رجب ١٤٤٨ هـ" with Eastern Arabic digits. Show it right to left.
String formatHijriJawi(HijriDate date) =>
    '${_arabicDigits(date.day)} ${hijriMonthsArabic[date.month - 1]} '
    '${_arabicDigits(date.year)} هـ';

String _arabicDigits(int value) => value
    .toString()
    .split('')
    .map((digit) => String.fromCharCode(0x0660 + int.parse(digit)))
    .join();

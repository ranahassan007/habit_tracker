/// 2026-12-06: the text used to store a day in the database.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The same day at midnight (removes the time).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// A day key as a UTC date. UTC has no daylight-saving changes, so counting
/// the days between two dates always works.
DateTime utcDayFromKey(String key) {
  final p = key.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

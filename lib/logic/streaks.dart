import 'dart:math' as math;
import '../utils/dates.dart';

class StreakInfo {
  /// Days in a row up to today (or up to yesterday if today is not done yet).
  final int current;

  /// The longest run of days in a row, ever.
  final int best;

  /// How many days the habit was done in total.
  final int total;

  const StreakInfo(this.current, this.best, this.total);
}

/// Works out the streaks from the days a habit was completed.
/// [doneKeys] holds day keys like "2026-12-06".
StreakInfo calculateStreaks(Set<String> doneKeys, DateTime today) {
  if (doneKeys.isEmpty) return const StreakInfo(0, 0, 0);

  // ---- best streak: walk through the days in order ----
  final days = doneKeys.map(utcDayFromKey).toList()..sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    final gap = days[i].difference(days[i - 1]).inDays;
    run = gap == 1 ? run + 1 : 1;
    if (run > best) best = run;
  }

  // ---- current streak: count backwards from today ----
  // A streak is still alive if you did it yesterday but not yet today.
  var cursor = DateTime.utc(today.year, today.month, today.day);
  if (!doneKeys.contains(dateKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  var current = 0;
  while (doneKeys.contains(dateKey(cursor))) {
    current++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return StreakInfo(current, best, doneKeys.length);
}

class CompletionInfo {
  final int done; // days done in the period
  final int days; // days in the period
  const CompletionInfo(this.done, this.days);

  double get rate => days == 0 ? 0 : done / days;
}

/// How many of the last [windowDays] days the habit was done.
/// A habit created 5 days ago is only judged on those 5 days.
CompletionInfo completionRate(
  Set<String> doneKeys,
  DateTime createdAt,
  DateTime today, {
  int windowDays = 30,
}) {
  final todayUtc = DateTime.utc(today.year, today.month, today.day);
  final createdUtc = DateTime.utc(createdAt.year, createdAt.month, createdAt.day);
  final sinceCreated = todayUtc.difference(createdUtc).inDays + 1;
  final window = math.min(windowDays, math.max(1, sinceCreated));

  var done = 0;
  for (var i = 0; i < window; i++) {
    if (doneKeys.contains(dateKey(todayUtc.subtract(Duration(days: i))))) done++;
  }
  return CompletionInfo(done, window);
}

class WeekCount {
  final DateTime start; // first day of the 7-day period
  final int count; // days done in it (0 - 7)
  const WeekCount(this.start, this.count);
}

/// Days done in each of the last [weeks] periods of 7 days, oldest first.
/// The newest period ends today.
List<WeekCount> weeklyCounts(Set<String> doneKeys, DateTime today, {int weeks = 8}) {
  final todayUtc = DateTime.utc(today.year, today.month, today.day);
  final result = <WeekCount>[];
  for (var w = weeks - 1; w >= 0; w--) {
    final end = todayUtc.subtract(Duration(days: w * 7));
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (doneKeys.contains(dateKey(end.subtract(Duration(days: i))))) count++;
    }
    result.add(WeekCount(end.subtract(const Duration(days: 6)), count));
  }
  return result;
}

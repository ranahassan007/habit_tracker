import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database_helper.dart';
import '../models/habit.dart';
import '../services/notification_service.dart';
import '../utils/dates.dart';

/// Everything the screens need: the habits and which days each one was done.
class HabitsState {
  final List<Habit> habits;
  final Map<int, Set<String>> done; // habit id -> day keys

  const HabitsState(this.habits, this.done);

  bool isDone(int habitId, String dayKey) =>
      done[habitId]?.contains(dayKey) ?? false;

  Set<String> daysOf(int habitId) => done[habitId] ?? const <String>{};
}

/// The "brain" of the app. Screens read its state and call its methods.
class HabitsNotifier extends AsyncNotifier<HabitsState> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final NotificationService _notifications = NotificationService.instance;

  /// Runs once when the provider is first used.
  @override
  Future<HabitsState> build() async {
    final loaded = await _load();
    _refreshReminders(loaded); // in the background, no need to wait
    return loaded;
  }

  Future<HabitsState> _load() async {
    final habits = await _db.getHabits();
    final done = await _db.getCompletions();
    return HabitsState(habits, done);
  }

  void _refreshReminders(HabitsState s) {
    final todayKey = dateKey(DateTime.now());
    final doneToday = {
      for (final h in s.habits)
        if (s.isDone(h.id!, todayKey)) h.id!,
    };
    _notifications.refreshAll(s.habits, doneToday).catchError((Object e) {
      debugPrint('Could not refresh the reminders: $e');
    });
  }

  Future<void> addHabit(Habit habit) async {
    final id = await _db.insertHabit(habit);
    await _notifications.scheduleDaily(habit.copyWith(id: id), skipToday: false);
    state = AsyncData(await _load());
  }

  /// Saves an edited habit and updates its reminder.
  Future<void> updateHabit(Habit habit) async {
    await _db.updateHabit(habit);
    final loaded = await _load();
    state = AsyncData(loaded);

    final id = habit.id!;
    if (habit.reminderMinutes == null) {
      await _notifications.cancel(id);
    } else {
      final doneToday = loaded.isDone(id, dateKey(DateTime.now()));
      await _notifications.scheduleDaily(habit, skipToday: doneToday);
    }
  }

  Future<void> deleteHabit(int habitId) async {
    // Remove it from the screen first, then from the database.
    final current = state.value;
    if (current != null) {
      final habits = current.habits.where((h) => h.id != habitId).toList();
      final done = {...current.done}..remove(habitId);
      state = AsyncData(HabitsState(habits, done));
    }
    await _db.deleteHabit(habitId);
    await _notifications.cancel(habitId);
  }

  /// Deletes all habits and their history, and cancels every reminder.
  Future<void> deleteAll() async {
    final current = state.value;
    state = const AsyncData(HabitsState([], {}));
    await _db.deleteAll();
    if (current != null) {
      for (final habit in current.habits) {
        await _notifications.cancel(habit.id!);
      }
    }
  }

  /// Marks a habit as done (or not done) on [day].
  Future<void> toggle(int habitId, DateTime day) async {
    final current = state.value;
    if (current == null) return;

    final key = dateKey(day);
    final nowDone = !current.isDone(habitId, key);

    // Update the screen immediately, then save in the background.
    final newDone = {
      for (final e in current.done.entries) e.key: {...e.value},
    };
    final days = newDone.putIfAbsent(habitId, () => <String>{});
    if (nowDone) {
      days.add(key);
    } else {
      days.remove(key);
    }
    state = AsyncData(HabitsState(current.habits, newDone));

    await _db.setCompletion(habitId, key, nowDone);

    // Smart reminder: done today -> next reminder is tomorrow;
    // undone today -> the reminder can still fire today.
    if (key == dateKey(DateTime.now())) {
      final habit = current.habits.firstWhere((h) => h.id == habitId);
      if (habit.reminderMinutes != null) {
        await _notifications.scheduleDaily(habit, skipToday: nowDone);
      }
    }
  }

  /// Sets the daily reminder of a habit, or removes it with null.
  Future<void> setReminder(int habitId, int? minutes) async {
    await _db.updateReminder(habitId, minutes);
    final loaded = await _load();
    state = AsyncData(loaded);

    if (minutes == null) {
      await _notifications.cancel(habitId);
    } else {
      final habit = loaded.habits.firstWhere((h) => h.id == habitId);
      final doneToday = loaded.isDone(habitId, dateKey(DateTime.now()));
      await _notifications.scheduleDaily(habit, skipToday: doneToday);
    }
  }
}

final habitsProvider =
    AsyncNotifierProvider<HabitsNotifier, HabitsState>(HabitsNotifier.new);

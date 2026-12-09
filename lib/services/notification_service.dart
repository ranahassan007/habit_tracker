import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/habit.dart';

/// Daily habit reminders. Every habit with a reminder gets ONE repeating
/// notification, and its notification id is the habit's id.
///
/// Smart part: if a habit is already done today, the first reminder is moved
/// to tomorrow, so you are not nagged about something you already did.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _testId = 999999;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      'Habit reminders',
      channelDescription: 'Daily reminders for your habits',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  /// Sets up the plugin and the phone's time zone. Safe to call many times,
  /// and it never throws: if something fails the app simply has no reminders.
  Future<void> init() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (e) {
        debugPrint('Could not read the time zone: $e');
      }
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings: settings);
      _ready = true;
    } catch (e) {
      debugPrint('Notifications could not be set up: $e');
    }
  }

  /// Asks for the notification permission (Android 13 and newer).
  /// Returns false if the user said no.
  Future<bool> requestPermission() async {
    await init();
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted != false;
    } catch (e) {
      debugPrint('Could not ask for permission: $e');
      return false;
    }
  }

  /// (Re)schedules the daily reminder of [habit].
  /// With [skipToday] the first reminder is tomorrow.
  Future<void> scheduleDaily(Habit habit, {required bool skipToday}) async {
    final minutes = habit.reminderMinutes;
    final id = habit.id;
    if (minutes == null || id == null) return;
    await init();
    if (!_ready) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: habit.name,
        body: 'Time for your habit. Keep your streak going!',
        scheduledDate: _firstTime(minutes, skipToday),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // "time" = repeat every day at the same time of day.
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Could not schedule the reminder: $e');
    }
  }

  Future<void> cancel(int habitId) async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancel(id: habitId);
    } catch (e) {
      debugPrint('Could not cancel the reminder: $e');
    }
  }

  /// Rebuilds every reminder. Called when the app starts, so reminders stay
  /// correct after a restart or a change of time zone.
  Future<void> refreshAll(List<Habit> habits, Set<int> doneTodayIds) async {
    for (final habit in habits) {
      if (habit.reminderMinutes == null || habit.id == null) continue;
      await scheduleDaily(habit, skipToday: doneTodayIds.contains(habit.id));
    }
  }

  /// Shows a notification right now, to check that everything works.
  Future<void> sendTest() async {
    await init();
    if (!_ready) return;
    try {
      await _plugin.show(
        id: _testId,
        title: 'Habit Tracker',
        body: 'This is a test. Reminders are working!',
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('Could not show the test notification: $e');
    }
  }

  /// The next time the reminder should fire.
  tz.TZDateTime _firstTime(int minutes, bool skipToday) {
    final now = tz.TZDateTime.now(tz.local);
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    var time = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (skipToday || !time.isAfter(now)) {
      time = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour, minute);
    }
    return time;
  }
}

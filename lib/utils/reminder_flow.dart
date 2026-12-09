import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';
import '../services/notification_service.dart';
import '../widgets/reminder_sheet.dart';

/// Opens the reminder sheet for [habit] and saves what the user chose.
/// Used by the Home screen and the habit detail screen.
Future<void> editHabitReminder(
  BuildContext context,
  WidgetRef ref,
  Habit habit,
) async {
  final result = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ReminderSheet(initialMinutes: habit.reminderMinutes),
  );
  if (result == null) return;

  final notifier = ref.read(habitsProvider.notifier);
  if (result == ReminderSheet.remove) {
    await notifier.setReminder(habit.id!, null);
    return;
  }

  final allowed = await NotificationService.instance.requestPermission();
  if (!context.mounted) return;
  if (!allowed) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Notifications are blocked. Please allow them in your phone settings.',
        ),
      ),
    );
    return;
  }
  await notifier.setReminder(habit.id!, result);
}

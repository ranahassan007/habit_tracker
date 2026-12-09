import 'package:flutter/material.dart';
import '../services/notification_service.dart';

/// Bottom sheet to choose, change or remove the daily reminder.
/// Closes with the time in minutes after midnight, or [ReminderSheet.remove].
class ReminderSheet extends StatefulWidget {
  final int? initialMinutes;
  const ReminderSheet({super.key, this.initialMinutes});

  /// Returned when the user chooses to remove the reminder.
  static const int remove = -1;

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.initialMinutes ?? 9 * 60; // default 09:00
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60),
    );
    if (picked != null) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _sendTest() async {
    await NotificationService.instance.requestPermission();
    await NotificationService.instance.sendTest();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Daily reminder',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'You will get a notification every day at this time. '
              'If you already did the habit that day, you are not reminded.',
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 18),
            Material(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: _pickTime,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.alarm_rounded, color: scheme.onPrimaryContainer),
                      const SizedBox(width: 12),
                      Text(
                        time.format(context),
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.edit_rounded,
                          size: 20, color: scheme.onPrimaryContainer),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save reminder'),
              onPressed: () => Navigator.pop(context, _minutes),
            ),
            if (widget.initialMinutes != null)
              TextButton(
                onPressed: () => Navigator.pop(context, ReminderSheet.remove),
                child: Text(
                  'Remove reminder',
                  style: TextStyle(color: scheme.error),
                ),
              ),
            TextButton(
              onPressed: _sendTest,
              child: const Text('Send a test notification'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import '../models/habit_style.dart';

/// One habit in the list.
///  - tap the check circle to mark it done (or undo)
///  - tap the rest of the card to open the habit's details
///  - tap the small pill to set or change the daily reminder
class HabitTile extends StatelessWidget {
  final Habit habit;
  final StreakInfo streak;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final VoidCallback onReminderTap;

  const HabitTile({
    super.key,
    required this.habit,
    required this.streak,
    required this.done,
    required this.onToggle,
    required this.onOpen,
    required this.onReminderTap,
  });

  String get _streakText {
    if (streak.current == 0) return 'No streak yet';
    final days = streak.current == 1 ? '1 day streak' : '${streak.current} day streak';
    return streak.best > streak.current ? '$days · Best ${streak.best}' : days;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = habitColor(habit.colorIndex);
    final reminder = habit.reminderMinutes;
    final hasReminder = reminder != null;

    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconFor(habit.iconKey), color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: done
                            ? scheme.onSurface.withValues(alpha: 0.55)
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 17,
                          color: streak.current > 0
                              ? Colors.orange
                              : scheme.outlineVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _streakText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: onReminderTap,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: hasReminder
                              ? color.withValues(alpha: 0.15)
                              : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasReminder
                                  ? Icons.notifications_active_rounded
                                  : Icons.notifications_none_rounded,
                              size: 15,
                              color: hasReminder ? color : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              hasReminder
                                  ? TimeOfDay(
                                      hour: reminder ~/ 60,
                                      minute: reminder % 60,
                                    ).format(context)
                                  : 'Add reminder',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: hasReminder ? color : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // The check circle: a big, easy target.
              InkWell(
                customBorder: const CircleBorder(),
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? color : Colors.transparent,
                      border: Border.all(
                        color: done ? color : scheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: done
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import '../models/habit_style.dart';
import '../providers/habits_provider.dart';
import '../utils/dates.dart';
import '../utils/reminder_flow.dart';
import '../widgets/habit_calendar.dart';
import '../widgets/weekly_bars.dart';
import 'add_habit_screen.dart';

/// Everything about one habit: streaks, completion rate, a calendar to fix
/// past days, a weekly chart, the reminder, and buttons to edit or delete.
class HabitDetailScreen extends ConsumerWidget {
  final int habitId;
  const HabitDetailScreen({super.key, required this.habitId});

  Habit? _find(List<Habit> habits) {
    for (final h in habits) {
      if (h.id == habitId) return h;
    }
    return null;
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: Text('"${habit.name}" and all of its history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(habitsProvider.notifier).deleteHabit(habit.id!);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitsProvider).value;
    if (state == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final habit = _find(state.habits);
    if (habit == null) return const Scaffold(body: SizedBox.shrink());

    final scheme = Theme.of(context).colorScheme;
    final color = habitColor(habit.colorIndex);
    final today = dateOnly(DateTime.now());
    final doneKeys = state.daysOf(habit.id!);

    final streak = calculateStreaks(doneKeys, today);
    final completion = completionRate(doneKeys, habit.createdAt, today);
    final weeks = weeklyCounts(doneKeys, today);
    final reminder = habit.reminderMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit details'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddHabitScreen(habit: habit)),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, ref, habit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          // ---------- header ----------
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                colors: [color, Color.lerp(color, Colors.black, 0.3)!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(iconFor(habit.iconKey), color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Started ${DateFormat('d MMM yyyy').format(habit.createdAt)}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _HeroStat(value: '${streak.current}', label: 'Current streak')),
                    const SizedBox(width: 10),
                    Expanded(child: _HeroStat(value: '${streak.best}', label: 'Best streak')),
                    const SizedBox(width: 10),
                    Expanded(child: _HeroStat(value: '${streak.total}', label: 'Days done')),
                  ],
                ),
              ],
            ),
          ),

          // ---------- completion rate ----------
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Last 30 days',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      Text(
                        '${(completion.rate * 100).round()}%',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: completion.rate,
                      minHeight: 10,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Done on ${completion.done} of ${completion.days} days',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),

          // ---------- calendar ----------
          const _SectionTitle('History'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
              child: Column(
                children: [
                  HabitCalendar(
                    doneKeys: doneKeys,
                    color: color,
                    onToggleDay: (day) => ref
                        .read(habitsProvider.notifier)
                        .toggle(habit.id!, day),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap a day to mark it done or undo it.',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),

          // ---------- weekly bars ----------
          const _SectionTitle('Last 8 weeks'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WeeklyBars(weeks: weeks, color: color),
                  const SizedBox(height: 10),
                  Text(
                    'Days done in each 7-day period. The last bar ends today.',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),

          // ---------- reminder ----------
          const _SectionTitle('Reminder'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  reminder == null
                      ? Icons.notifications_none_rounded
                      : Icons.notifications_active_rounded,
                  color: color,
                ),
              ),
              title: const Text(
                'Daily reminder',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                reminder == null
                    ? 'Off'
                    : TimeOfDay(hour: reminder ~/ 60, minute: reminder % 60)
                        .format(context),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => editHabitReminder(context, ref, habit),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

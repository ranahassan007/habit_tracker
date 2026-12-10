import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../logic/streaks.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';
import '../utils/brand.dart';
import '../utils/dates.dart';
import '../utils/reminder_flow.dart';
import '../widgets/app_logo.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';
import '../widgets/week_strip.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late DateTime _selected; // the day being shown

  @override
  void initState() {
    super.initState();
    _selected = dateOnly(DateTime.now());
  }

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (day == today) return 'Today';
    if (day == yesterday) return 'Yesterday';
    return DateFormat('EEE, d MMM').format(day);
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<bool> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: Text(
          '"${habit.name}" and all of its history will be removed.',
        ),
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
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    // Watching the provider rebuilds this screen whenever the data changes.
    final habitsAsync = ref.watch(habitsProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 38),
            const SizedBox(width: 12),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: const Text(
                  appName,
                  maxLines: 1,
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(const AddHabitScreen()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: habitsAsync.when(
        data: _buildBody,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text('Something went wrong.\n$error', textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(HabitsState state) {
    final scheme = Theme.of(context).colorScheme;
    final today = dateOnly(DateTime.now());
    final key = dateKey(_selected);
    final habits = state.habits;
    final doneCount = habits.where((h) => state.isDone(h.id!, key)).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      children: [
        WeekStrip(
          selected: _selected,
          onSelected: (day) => setState(() => _selected = day),
        ),
        const SizedBox(height: 16),
        ProgressCard(
          label: _dayLabel(_selected),
          done: doneCount,
          total: habits.length,
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              const Text(
                'Your habits',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                habits.length == 1 ? '1 habit' : '${habits.length} habits',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (habits.isEmpty)
          const _EmptyState()
        else
          for (final habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Dismissible(
                key: ValueKey(habit.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(habit),
                onDismissed: (_) =>
                    ref.read(habitsProvider.notifier).deleteHabit(habit.id!),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(Icons.delete_rounded, color: scheme.onErrorContainer),
                ),
                child: HabitTile(
                  habit: habit,
                  streak: calculateStreaks(state.daysOf(habit.id!), today),
                  done: state.isDone(habit.id!, key),
                  onToggle: () => ref
                      .read(habitsProvider.notifier)
                      .toggle(habit.id!, _selected),
                  onOpen: () => _open(HabitDetailScreen(habitId: habit.id!)),
                  onReminderTap: () => editHabitReminder(context, ref, habit),
                ),
              ),
            ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: 46,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No habits yet.\nTap New habit to start your first streak.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

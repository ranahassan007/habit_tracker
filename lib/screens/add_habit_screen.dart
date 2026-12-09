import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../models/habit_style.dart';
import '../providers/habits_provider.dart';
import '../services/notification_service.dart';

/// Creates a new habit, or edits [habit] when one is given.
class AddHabitScreen extends ConsumerStatefulWidget {
  final Habit? habit;
  const AddHabitScreen({super.key, this.habit});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final TextEditingController _name = TextEditingController();
  String _iconKey = habitIcons.keys.first;
  int _colorIndex = 0;
  bool _reminderOn = false;
  int _reminderMinutes = 9 * 60; // 09:00
  String? _error;

  bool get _editing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    if (h != null) {
      _name.text = h.name;
      _iconKey = h.iconKey;
      _colorIndex = h.colorIndex;
      _reminderOn = h.reminderMinutes != null;
      _reminderMinutes = h.reminderMinutes ?? 9 * 60;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _toggleReminder(bool on) async {
    if (on) {
      final allowed = await NotificationService.instance.requestPermission();
      if (!mounted) return;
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
    }
    setState(() => _reminderOn = on);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminderMinutes ~/ 60,
        minute: _reminderMinutes % 60,
      ),
    );
    if (picked != null) {
      setState(() => _reminderMinutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a name.');
      return;
    }
    final notifier = ref.read(habitsProvider.notifier);
    final habit = Habit(
      id: widget.habit?.id,
      name: name,
      iconKey: _iconKey,
      colorIndex: _colorIndex,
      createdAt: widget.habit?.createdAt ?? DateTime.now(),
      reminderMinutes: _reminderOn ? _reminderMinutes : null,
    );
    if (_editing) {
      await notifier.updateHabit(habit);
    } else {
      await notifier.addHabit(habit);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = habitColor(_colorIndex);

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit habit' : 'New habit')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Preview of the chosen icon and colour.
          Center(
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(iconFor(_iconKey), size: 44, color: color),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            autofocus: !_editing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'For example: Drink water',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Icon',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final entry in habitIcons.entries)
                _IconChoice(
                  icon: entry.value,
                  color: color,
                  selected: _iconKey == entry.key,
                  onTap: () => setState(() => _iconKey = entry.key),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Colour',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < habitColors.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _colorIndex = i),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: habitColors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _colorIndex == i
                            ? scheme.onSurface
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: _colorIndex == i
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  secondary: Icon(Icons.notifications_active_rounded, color: color),
                  title: const Text(
                    'Daily reminder',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Get a notification every day'),
                  value: _reminderOn,
                  onChanged: _toggleReminder,
                ),
                if (_reminderOn) ...[
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: const Icon(Icons.alarm_rounded),
                    title: const Text('Time'),
                    trailing: Text(
                      TimeOfDay(
                        hour: _reminderMinutes ~/ 60,
                        minute: _reminderMinutes % 60,
                      ).format(context),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    onTap: _pickTime,
                  ),
                ],
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 18),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.check_rounded),
            label: Text(_editing ? 'Save changes' : 'Save habit'),
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _IconChoice({
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? color : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: selected ? Colors.white : scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/dates.dart';

/// A month calendar. Days the habit was done are filled with its colour.
/// Tap a day (not in the future) to mark it done or undo it.
class HabitCalendar extends StatefulWidget {
  final Set<String> doneKeys;
  final Color color;
  final ValueChanged<DateTime> onToggleDay;

  const HabitCalendar({
    super.key,
    required this.doneKeys,
    required this.color,
    required this.onToggleDay,
  });

  @override
  State<HabitCalendar> createState() => _HabitCalendarState();
}

class _HabitCalendarState extends State<HabitCalendar> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isCurrentMonth = _month.year == now.year && _month.month == now.month;

    final firstOfMonth = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (firstOfMonth.weekday + 6) % 7; // Monday = 0
    final rows = ((leading + daysInMonth) / 7).ceil();

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => _changeMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                DateFormat('MMMM yyyy').format(_month),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: isCurrentMonth ? null : () => _changeMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            // 2024-01-01 was a Monday, so these are Mon, Tue, ... Sun.
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    DateFormat('E').format(DateTime(2024, 1, 1 + i))[0],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _buildCell(
                    r * 7 + c - leading + 1,
                    daysInMonth,
                    today,
                    scheme,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildCell(int dayNumber, int daysInMonth, DateTime today, ColorScheme scheme) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const AspectRatio(aspectRatio: 1, child: SizedBox.shrink());
    }
    final date = DateTime(_month.year, _month.month, dayNumber);
    final isFuture = date.isAfter(today);
    final isToday = date == today;
    final done = widget.doneKeys.contains(dateKey(date));

    return Padding(
      padding: const EdgeInsets.all(2.5),
      child: AspectRatio(
        aspectRatio: 1,
        child: Material(
          color: done ? widget.color : Colors.transparent,
          shape: CircleBorder(
            side: isToday && !done
                ? BorderSide(color: widget.color, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: isFuture ? null : () => widget.onToggleDay(date),
            child: Center(
              child: Text(
                '$dayNumber',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: done || isToday ? FontWeight.w800 : FontWeight.w500,
                  color: done
                      ? Colors.white
                      : isFuture
                          ? scheme.outlineVariant
                          : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

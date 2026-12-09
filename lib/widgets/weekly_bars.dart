import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../logic/streaks.dart';

/// Simple bar chart: how many days were done in each 7-day period.
class WeeklyBars extends StatelessWidget {
  final List<WeekCount> weeks;
  final Color color;
  const WeeklyBars({super.key, required this.weeks, required this.color});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final week in weeks)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${week.count}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 18,
                    height: 6 + 84 * (week.count / 7),
                    decoration: BoxDecoration(
                      color: week.count == 0 ? scheme.surfaceContainerHigh : color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('d MMM').format(week.start),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: TextStyle(fontSize: 9.5, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

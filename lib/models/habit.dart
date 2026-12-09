/// One habit, for example "Drink water".
class Habit {
  final int? id;
  final String name;
  final String iconKey; // see habit_style.dart
  final int colorIndex; // position in habitColors
  final DateTime createdAt;

  /// Reminder time as minutes after midnight (540 = 09:00). null = no
  /// reminder.
  final int? reminderMinutes;

  const Habit({
    this.id,
    required this.name,
    required this.iconKey,
    required this.colorIndex,
    required this.createdAt,
    this.reminderMinutes,
  });

  /// A copy with some values changed. Use clearReminder to remove the reminder.
  Habit copyWith({int? id, int? reminderMinutes, bool clearReminder = false}) {
    return Habit(
      id: id ?? this.id,
      name: name,
      iconKey: iconKey,
      colorIndex: colorIndex,
      createdAt: createdAt,
      reminderMinutes:
          clearReminder ? null : (reminderMinutes ?? this.reminderMinutes),
    );
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'icon': iconKey,
        'color': colorIndex,
        'created_at': createdAt.toIso8601String(),
        'reminder_minutes': reminderMinutes,
      };

  factory Habit.fromMap(Map<String, Object?> map) => Habit(
        id: map['id'] as int?,
        name: map['name'] as String,
        iconKey: map['icon'] as String,
        colorIndex: map['color'] as int,
        createdAt: DateTime.parse(map['created_at'] as String),
        reminderMinutes: map['reminder_minutes'] as int?,
      );
}

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/habit.dart';

/// All database work lives here, so screens never write SQL themselves.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final folder = await getDatabasesPath();
    return openDatabase(
      join(folder, 'habit_tracker.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            icon TEXT NOT NULL,
            color INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            reminder_minutes INTEGER
          )
        ''');
        // One row = "this habit was done on this day".
        await db.execute('''
          CREATE TABLE completions (
            habit_id INTEGER NOT NULL,
            day TEXT NOT NULL,
            PRIMARY KEY (habit_id, day)
          )
        ''');
      },
    );
  }

  Future<int> insertHabit(Habit habit) async {
    final db = await database;
    return db.insert('habits', habit.toMap());
  }

  Future<List<Habit>> getHabits() async {
    final db = await database;
    final rows = await db.query('habits', orderBy: 'id ASC');
    return rows.map(Habit.fromMap).toList();
  }

  /// Saves changes to a habit (name, icon, colour and reminder).
  Future<void> updateHabit(Habit habit) async {
    final db = await database;
    await db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  /// Sets (or clears, with null) the daily reminder time of a habit.
  Future<void> updateReminder(int id, int? minutes) async {
    final db = await database;
    await db.update(
      'habits',
      {'reminder_minutes': minutes},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes the habit and all of its completed days.
  Future<void> deleteHabit(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('completions', where: 'habit_id = ?', whereArgs: [id]);
      await txn.delete('habits', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Removes every habit and every completed day.
  Future<void> deleteAll() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('completions');
      await txn.delete('habits');
    });
  }

  /// habit id -> the days (like "2026-12-06") it was done.
  Future<Map<int, Set<String>>> getCompletions() async {
    final db = await database;
    final rows = await db.query('completions');
    final result = <int, Set<String>>{};
    for (final row in rows) {
      final habitId = row['habit_id'] as int;
      final day = row['day'] as String;
      result.putIfAbsent(habitId, () => <String>{}).add(day);
    }
    return result;
  }

  Future<void> setCompletion(int habitId, String day, bool done) async {
    final db = await database;
    if (done) {
      await db.insert(
        'completions',
        {'habit_id': habitId, 'day': day},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await db.delete(
        'completions',
        where: 'habit_id = ? AND day = ?',
        whereArgs: [habitId, day],
      );
    }
  }
}

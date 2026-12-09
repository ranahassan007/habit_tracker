import 'package:flutter/material.dart';

/// Icons a habit can use. The key is what gets stored in the database.
const Map<String, IconData> habitIcons = {
  'water': Icons.water_drop_rounded,
  'run': Icons.directions_run_rounded,
  'walk': Icons.directions_walk_rounded,
  'workout': Icons.fitness_center_rounded,
  'book': Icons.menu_book_rounded,
  'meditate': Icons.self_improvement_rounded,
  'sleep': Icons.bedtime_rounded,
  'food': Icons.restaurant_rounded,
  'code': Icons.code_rounded,
  'music': Icons.music_note_rounded,
  'journal': Icons.edit_note_rounded,
  'money': Icons.savings_rounded,
  'clean': Icons.cleaning_services_rounded,
  'phone': Icons.phonelink_off_rounded,
  'star': Icons.star_rounded,
};

const List<Color> habitColors = [
  Color(0xFF26A69A),
  Color(0xFF42A5F5),
  Color(0xFF7E57C2),
  Color(0xFFEC407A),
  Color(0xFFFFA726),
  Color(0xFF66BB6A),
  Color(0xFFEF5350),
  Color(0xFF8D6E63),
];

IconData iconFor(String key) => habitIcons[key] ?? Icons.star_rounded;

Color habitColor(int index) => habitColors[index % habitColors.length];

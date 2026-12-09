import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // ProviderScope is where all Riverpod providers live.
  runApp(const ProviderScope(child: HabitTrackerApp()));
}

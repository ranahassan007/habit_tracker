import 'package:flutter/material.dart';

const String appName = 'Habit Tracker';

/// Gradient used by the progress card.
const List<Color> heroColors = [Color(0xFF00897B), Color(0xFF26A69A)];

/// Background of cards and tiles (white in light mode).
Color cardSurface(BuildContext context) {
  final theme = Theme.of(context);
  return theme.brightness == Brightness.light
      ? Colors.white
      : theme.colorScheme.surfaceContainerLow;
}

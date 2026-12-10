import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/brand.dart';
import '../widgets/app_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<String> _features = [
    'Daily streaks',
    'Smart reminders',
    'Calendar history',
    'Weekly chart',
    '7-day catch-up',
    'Light & dark theme',
    'Works offline',
    'Private: stays on your phone',
  ];

  static const List<(IconData, String, String)> _steps = [
    (
      Icons.add_circle_rounded,
      'Add a habit',
      'Tap New habit, type a name, choose an icon and a colour, and turn on a '
          'daily reminder if you like.',
    ),
    (
      Icons.check_circle_rounded,
      'Check it off',
      'Tap the round circle on the right when you have done it. Tap it again '
          'to undo. Use the 7-day strip at the top to catch up on earlier days.',
    ),
    (
      Icons.local_fire_department_rounded,
      'Build your streak',
      'Do a habit every day to grow its flame streak. If you miss a day the '
          'streak starts again. Yesterday\'s streak stays alive until today ends.',
    ),
    (
      Icons.insights_rounded,
      'See the details',
      'Tap a habit\'s card to see your best streak, your completion rate, a '
          'calendar and a weekly chart. Tap a day in the calendar to fix it.',
    ),
    (
      Icons.notifications_active_rounded,
      'Reminders',
      'Tap the bell under a habit to choose the time. You are not reminded '
          'about a habit you already did that day.',
    ),
    (
      Icons.edit_rounded,
      'Edit or delete',
      'On the details screen, use the pencil to edit a habit. Swipe a habit '
          'to the left, or use the bin, to delete it. You are asked to confirm.',
    ),
    (
      Icons.settings_rounded,
      'Settings',
      'Choose a Light, Dark or System theme, send a test notification, or '
          'delete all data.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          // ---- Header ----
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: heroColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: heroColors.first.withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const AppLogo(size: 84, ring: true),
                const SizedBox(height: 16),
                const Text(
                  appName,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version $appVersion',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Small steps, every day.',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.95),
                  ),
                ),
              ],
            ),
          ),

          // ---- About this app ----
          const _SectionTitle('About this app'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Habit Tracker helps you build good habits one day at a time. '
                    'Add the habits you care about, check them off each day, and '
                    'watch your streaks grow. Reminders keep you on track, and the '
                    'details screen shows your progress with a calendar and charts. '
                    'Everything is stored on your phone, so it works without '
                    'internet and your data stays private.',
                    style: TextStyle(fontSize: 15, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final feature in _features)
                        Chip(
                          label: Text(feature),
                          visualDensity: VisualDensity.compact,
                          backgroundColor: scheme.primaryContainer,
                          side: BorderSide.none,
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---- How to use ----
          const _SectionTitle('How to use'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: Column(
                children: [
                  for (final step in _steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _IconBox(step.$1),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.$2,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  step.$3,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.45,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---- Developer ----
          const _SectionTitle('About the developer'),
          const Card(
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: _IconBox(Icons.code_rounded),
              title: Text('Developed by', style: TextStyle(fontSize: 13)),
              subtitle: Text(
                developerName,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ),

          // ---- Contact ----
          const _SectionTitle('Contact'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: _IconBox(
                Icons.email_rounded,
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
              ),
              title: const Text('Email', style: TextStyle(fontSize: 13)),
              subtitle: const Text(
                developerEmail,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.copy_rounded, size: 20),
              onTap: () {
                Clipboard.setData(const ClipboardData(text: developerEmail));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email copied')),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text('© $developerName', style: TextStyle(fontSize: 13)),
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

class _IconBox extends StatelessWidget {
  final IconData icon;
  final Color? background;
  final Color? foreground;
  const _IconBox(this.icon, {this.background, this.foreground});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: foreground ?? scheme.onPrimaryContainer),
    );
  }
}

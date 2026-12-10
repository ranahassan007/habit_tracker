import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habits_provider.dart';
import '../providers/theme_provider.dart';
import '../services/notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _testNotification(BuildContext context) async {
    final allowed = await NotificationService.instance.requestPermission();
    if (!context.mounted) return;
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
    await NotificationService.instance.sendTest();
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final count = ref.read(habitsProvider).value?.habits.length ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all data?'),
        content: Text(
          count == 0
              ? 'There is nothing to delete.'
              : 'This permanently deletes all $count '
                  '${count == 1 ? 'habit' : 'habits'} and their history. '
                  'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          if (count > 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete everything'),
            ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(habitsProvider.notifier).deleteAll();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All data deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          // ---- Appearance ----
          const _SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.phone_android_rounded),
                      label: Text('System'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (s) =>
                      ref.read(themeProvider.notifier).setMode(s.first),
                ),
              ),
            ),
          ),

          // ---- Notifications ----
          const _SectionTitle('Notifications'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: const _IconBox(Icons.notifications_active_rounded),
              title: const Text(
                'Send a test notification',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Check that reminders work on this phone'),
              trailing: const Icon(Icons.send_rounded, size: 20),
              onTap: () => _testNotification(context),
            ),
          ),

          // ---- Data ----
          const _SectionTitle('Data'),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: _IconBox(
                Icons.delete_forever_rounded,
                background: scheme.errorContainer,
                foreground: scheme.onErrorContainer,
              ),
              title: Text(
                'Delete all data',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: scheme.error,
                ),
              ),
              subtitle: const Text('Removes every habit and its history'),
              onTap: () => _deleteAll(context, ref),
            ),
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

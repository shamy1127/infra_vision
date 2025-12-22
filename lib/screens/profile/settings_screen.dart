import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/providers/theme_provider.dart';
import 'package:infravision/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text('Appearance',
                style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: Icon(Icons.brightness_6, color: colorScheme.primary),
            title: const Text('Theme'),
            subtitle: Text(themeMode == ThemeMode.light
                ? 'Light'
                : themeMode == ThemeMode.dark
                    ? 'Dark'
                    : 'System'),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              underline: const SizedBox(),
              onChanged: (mode) {
                if (mode != null) {
                  ref.read(themeModeProvider.notifier).setThemeMode(mode);
                }
              },
              items: const [
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                DropdownMenuItem(
                    value: ThemeMode.system, child: Text('System')),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text('Notifications',
                style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary, fontWeight: FontWeight.w600)),
          ),
          SwitchListTile(
            secondary: Icon(Icons.notifications, color: colorScheme.primary),
            title: const Text('Push Notifications'),
            subtitle:
                const Text('Receive notifications about tasks and updates'),
            value: true,
            onChanged: (value) {},
          ),
          SwitchListTile(
            secondary: Icon(Icons.email, color: colorScheme.primary),
            title: const Text('Email Notifications'),
            subtitle: const Text('Receive email updates'),
            value: true,
            onChanged: (value) {},
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text('Language',
                style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary, fontWeight: FontWeight.w600)),
          ),
          ListTile(
            leading: Icon(Icons.language, color: colorScheme.primary),
            title: const Text('App Language'),
            subtitle: const Text('English'),
            trailing: Icon(Icons.chevron_right,
                color: colorScheme.onSurface.withValues(alpha: 0.4)),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

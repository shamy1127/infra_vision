import 'package:infravision/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/providers/theme_provider.dart';
import 'package:infravision/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the AsyncNotifier state
    final themeState = ref.watch(themeModeProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: [
          _buildSectionHeader('Appearance', textTheme, colorScheme),

          // Theme selection handling the AsyncValue state
          themeState.when(
            data: (mode) => ListTile(
              leading:
                  Icon(Icons.brightness_6_outlined, color: colorScheme.primary),
              title: const Text('Theme Mode'),
              subtitle: Text(_getThemeName(mode)),
              trailing: DropdownButton<ThemeMode>(
                value: mode,
                underline: const SizedBox(),
                borderRadius: BorderRadius.circular(AppRadius.md),
                onChanged: (newMode) {
                  if (newMode != null) {
                    ref.read(themeModeProvider.notifier).setThemeMode(newMode);
                  }
                },
                items: const [
                  DropdownMenuItem(
                      value: ThemeMode.light, child: Text('Light')),
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                  DropdownMenuItem(
                      value: ThemeMode.system, child: Text('System')),
                ],
              ),
            ),
            loading: () => const ListTile(
              leading: CircularProgressIndicator(strokeWidth: 2),
              title: Text('Loading preferences...'),
            ),
            error: (_, __) => const ListTile(
              leading: Icon(Icons.error_outline, color: Colors.red),
              title: Text('Error loading theme'),
            ),
          ),

          const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),

          _buildSectionHeader('System Notifications', textTheme, colorScheme),
          SwitchListTile(
            secondary: Icon(Icons.notifications_active_outlined,
                color: colorScheme.primary),
            title: const Text('Push Alerts'),
            subtitle: const Text('Receive real-time task updates'),
            activeColor: colorScheme.primary,
            value: true, // Connect to a NotificationSettingsProvider in future
            onChanged: (value) {},
          ),
          SwitchListTile(
            secondary: Icon(Icons.mark_email_unread_outlined,
                color: colorScheme.primary),
            title: const Text('Email Summaries'),
            subtitle: const Text('Weekly construction progress reports'),
            activeColor: colorScheme.primary,
            value: true,
            onChanged: (value) {},
          ),

          const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),

          _buildSectionHeader('Localization', textTheme, colorScheme),
          ListTile(
            leading: Icon(Icons.translate, color: colorScheme.primary),
            title: const Text('App Language'),
            subtitle: const Text('English (Default)'),
            trailing: Icon(Icons.arrow_forward_ios,
                size: 14, color: colorScheme.onSurface.withOpacity(0.3)),
            onTap: () {
              // Logic for language selection (Hindi/Marathi/English)
            },
          ),

          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text(
              'User ID: ${ref.watch(currentUserProvider)?.id ?? "Not Logged In"}',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurface.withOpacity(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
      String title, TextTheme textTheme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'Device System';
    }
  }
}

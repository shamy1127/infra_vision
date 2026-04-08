import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/theme.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current user state for real-time profile updates
    final currentUser = ref.watch(currentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Account & Settings',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // User Profile Header Section
            _buildProfileHeader(context, currentUser, colorScheme, textTheme),

            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),

            // System Configuration Section
            _buildSectionHeader('Preferences', textTheme, colorScheme),
            _MenuItem(
              icon: Icons.settings_outlined,
              title: 'App Settings',
              onTap: () => context.push(AppRoutes.settings),
            ),
            _MenuItem(
              icon: Icons.dark_mode_outlined,
              title: 'Appearance',
              onTap: () => context.push(AppRoutes.settings),
            ),

            const SizedBox(height: AppSpacing.lg),
            _buildSectionHeader('Support & Legal', textTheme, colorScheme),
            _MenuItem(
              icon: Icons.info_outline,
              title: 'About InfraVision',
              onTap: () => _showAboutDialog(context),
            ),
            _MenuItem(
              icon: Icons.description_outlined,
              title: 'Privacy Policy',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.help_outline,
              title: 'Help Center',
              onTap: () {},
            ),

            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),

            // Destructive Actions Section
            _MenuItem(
              icon: Icons.logout_rounded,
              title: 'Sign Out',
              iconColor: Colors.red,
              titleColor: Colors.red,
              onTap: () => _showLogoutConfirmation(context, ref),
            ),

            const SizedBox(height: AppSpacing.xxl),
            _buildAppVersion(textTheme, colorScheme),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, dynamic user,
      ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: AppSpacing.paddingLg,
      color: colorScheme.surface,
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: colorScheme.primary.withOpacity(0.1),
            child: Icon(Icons.engineering_outlined,
                size: 40, color: colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Loading Profile...',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  user?.role.displayName ?? '',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.arrow_forward_ios,
                size: 16, color: colorScheme.onSurface.withOpacity(0.3)),
            onPressed: () => context.push(AppRoutes.profile),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
      String title, TextTheme textTheme, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAppVersion(TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          'InfraVision v1.0.0',
          style: textTheme.bodySmall
              ?.copyWith(color: colorScheme.onSurface.withOpacity(0.4)),
        ),
        Text(
          'Proudly built for Indian Construction Management',
          style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.3), fontSize: 10),
        ),
      ],
    );
  }

  void _showLogoutConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
            'Are you sure you want to log out of the InfraVision portal?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authNotifierProvider.notifier).logout();
              // The AuthGate in nav.dart handles redirection automatically
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: 'InfraVision',
        applicationVersion: '1.0.0',
        applicationIcon:
            Icon(Icons.engineering, color: colorScheme.primary, size: 40),
        children: [
          const SizedBox(height: 16),
          Text(
            'InfraVision is a professional civil construction management platform designed for seamless coordination between Builders and Contractors.',
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(icon,
          color: iconColor ?? colorScheme.onSurface.withOpacity(0.7)),
      title: Text(title,
          style: textTheme.titleMedium?.copyWith(color: titleColor)),
      trailing: Icon(Icons.chevron_right,
          size: 20, color: colorScheme.onSurface.withOpacity(0.2)),
      onTap: onTap,
    );
  }
}

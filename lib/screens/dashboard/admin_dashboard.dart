import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/providers/project_provider.dart'; // For live project data
import 'package:infravision/services/auth_service.dart';
import 'package:infravision/theme.dart';

/// Reactive provider to fetch all users in the system
final allUsersStreamProvider = StreamProvider((ref) {
  // Watching the AuthService to get real-time user updates from Firestore
  return Stream.fromFuture(AuthService().getAllUsers());
  // Note: For true real-time, AuthService should have a getUsersStream()
});

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    // Watching the Reactive Streams we built earlier
    final projectsAsync = ref.watch(projectsStreamProvider);
    final usersAsync = ref.watch(allUsersStreamProvider);

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: colorScheme.surface,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'InfraVision',
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (currentUser != null)
                      Text(
                        'Admin: ${currentUser.name}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.paddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System Overview',
                      style: textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // User Metrics Section
                    usersAsync.when(
                      data: (users) {
                        final builders = users
                            .where((u) => u.role == UserRole.BUILDER)
                            .length;
                        final contractors = users
                            .where((u) => u.role == UserRole.CONTRACTOR)
                            .length;
                        final admins =
                            users.where((u) => u.role == UserRole.ADMIN).length;

                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.people,
                                    label: 'Total Users',
                                    value: '${users.length}',
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.engineering,
                                    label: 'Builders',
                                    value: '$builders',
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.construction,
                                    label: 'Contractors',
                                    value: '$contractors',
                                    color: Colors.orange,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _MetricCard(
                                    icon: Icons.admin_panel_settings,
                                    label: 'Admins',
                                    value: '$admins',
                                    color: Colors.purple,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                      loading: () => const _DashboardShimmer(),
                      error: (error, stack) =>
                          Center(child: Text('Error loading users: $error')),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Project Metrics Section
                    projectsAsync.when(
                      data: (projects) => _MetricCard(
                        icon: Icons.business,
                        label: 'Active Ongoing Projects',
                        value:
                            '${projects.where((p) => p.status == ProjectStatus.ONGOING).length}',
                        color: Colors.green,
                      ),
                      loading: () => const SizedBox.shrink(),
                      error: (error, stack) => const SizedBox.shrink(),
                    ),

                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Quick Actions',
                      style: textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _QuickActionButton(
                      icon: Icons.people_alt_outlined,
                      label: 'User Management',
                      onTap: () {},
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _QuickActionButton(
                      icon: Icons.analytics_outlined,
                      label: 'System Logs',
                      onTap: () {},
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _QuickActionButton(
                      icon: Icons.cloud_done_outlined,
                      label: 'Database Backup',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardShimmer extends StatelessWidget {
  const _DashboardShimmer();
  @override
  Widget build(BuildContext context) {
    return const Center(
        child: Padding(
      padding: EdgeInsets.all(20.0),
      child: CircularProgressIndicator(),
    ));
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colorScheme.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(Icons.chevron_right,
                color: colorScheme.onSurface.withOpacity(0.3)),
          ],
        ),
      ),
    );
  }
}

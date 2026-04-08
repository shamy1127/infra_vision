import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/providers/notification_provider.dart';
import 'package:infravision/screens/projects/add_project_screen.dart';
import 'package:infravision/screens/tasks/add_task_screen.dart'; // NEW: Import for Task Deployment
import 'package:infravision/theme.dart';
import 'package:infravision/models/project_model.dart';

class BuilderDashboard extends ConsumerWidget {
  const BuilderDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    // Watching the real-time streams
    final projectsAsync = ref.watch(projectsStreamProvider);
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);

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
                        'Project Manager: ${currentUser.name.split(' ').first}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                _NotificationBadge(
                  count: unreadCountAsync.value ?? 0,
                  onTap: () => context.push(AppRoutes.notifications),
                  colorScheme: colorScheme,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
            ),
            SliverToBoxAdapter(
              child: projectsAsync.when(
                data: (projects) {
                  // Reactive calculation of business metrics
                  final ongoingProjects = projects
                      .where((p) => p.status == ProjectStatus.ONGOING)
                      .toList();

                  final delayedCount = ongoingProjects
                      .where((p) =>
                          p.expectedCompletionDate.isBefore(DateTime.now()))
                      .length;

                  final completedCount = projects
                      .where((p) => p.status == ProjectStatus.COMPLETED)
                      .length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeroBanner(colorScheme: colorScheme),
                      const SizedBox(height: AppSpacing.lg),

                      Padding(
                        padding: AppSpacing.horizontalLg,
                        child: Text(
                          'Executive Overview',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Metrics Grid
                      Padding(
                        padding: AppSpacing.horizontalLg,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryCard(
                                    icon: Icons.business,
                                    label: 'Total Sites',
                                    value: '${projects.length}',
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _SummaryCard(
                                    icon: Icons.play_circle_outline,
                                    label: 'Ongoing',
                                    value: '${ongoingProjects.length}',
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryCard(
                                    icon: Icons.assignment_late_outlined,
                                    label: 'Delayed',
                                    value: '$delayedCount',
                                    color: Colors.red,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _SummaryCard(
                                    icon: Icons.verified_outlined,
                                    label: 'Handed Over',
                                    value: '$completedCount',
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),
                      _ProjectListHeader(
                        title: 'Priority Sites',
                        onViewAll: () => context.push(AppRoutes.home),
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      ongoingProjects.isEmpty
                          ? _NoProjectsPlaceholder()
                          : SizedBox(
                              height: 220,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: AppSpacing.horizontalLg,
                                itemCount: ongoingProjects.length,
                                itemBuilder: (context, index) {
                                  return _ProjectCard(
                                      project: ongoingProjects[index]);
                                },
                              ),
                            ),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  );
                },
                loading: () => const _DashboardLoader(),
                error: (error, stack) =>
                    Center(child: Text('Data Sync Error: $error')),
              ),
            ),
          ],
        ),
      ),
      // UPDATED: Stacked Floating Action Buttons for Site & Task Management
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // NEW: Button to Deploy a Task to a site contractor
          FloatingActionButton.extended(
            heroTag: 'add_task_btn',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddTaskScreen()),
              );
            },
            icon: const Icon(Icons.assignment_add),
            label: const Text('Deploy Task'),
            backgroundColor: Colors.orange, // Distinct color for task actions
            foregroundColor: Colors.white,
            elevation: 4,
          ),
          const SizedBox(height: 12),
          // EXISTING: Button to Initialize a New Site
          FloatingActionButton.extended(
            heroTag: 'add_site_btn',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const AddProjectScreen()),
              );
            },
            icon: const Icon(Icons.add_business_outlined),
            label: const Text('New Site'),
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            elevation: 4,
          ),
        ],
      ),
    );
  }
}

// --- ALL REQUIRED SUB-WIDGETS DEFINED BELOW ---

class _HeroBanner extends StatelessWidget {
  final ColorScheme colorScheme;
  const _HeroBanner({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.horizontalLg,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 160,
          width: double.infinity,
          color: colorScheme.primaryContainer.withOpacity(0.5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Icon(Icons.architecture, size: 80, color: Colors.black12),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  ),
                ),
              ),
              const Positioned(
                bottom: 16,
                left: 16,
                child: Text(
                  'Building the Future',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  final ColorScheme colorScheme;

  const _NotificationBadge({
    required this.count,
    required this.onTap,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.notifications_outlined, color: colorScheme.primary),
          onPressed: onTap,
        ),
        if (count > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                  color: Colors.red, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$count',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}

class _DashboardLoader extends StatelessWidget {
  const _DashboardLoader();
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 300,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label,
              style: TextStyle(
                  fontSize: 12, color: colorScheme.onSurface.withOpacity(0.6))),
        ],
      ),
    );
  }
}

class _ProjectListHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _ProjectListHeader({
    required this.title,
    required this.onViewAll,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.horizontalLg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          TextButton(onPressed: onViewAll, child: const Text('See All')),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final ProjectModel project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colorScheme.outline.withOpacity(0.1)),
        ),
        child: InkWell(
          onTap: () => context.push('${AppRoutes.projectDetail}/${project.id}'),
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(Icons.location_city,
                          color: colorScheme.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        project.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(project.city,
                    style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurface.withOpacity(0.5))),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: project.progress / 100,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 4),
                Text('${project.progress.toInt()}% Complete',
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoProjectsPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: AppSpacing.horizontalLg,
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1)),
      ),
      child: const Center(
        child: Text('No active sites. Click "New Site" to begin.'),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/providers/task_provider.dart';
import 'package:infravision/providers/project_provider.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class ContractorDashboard extends ConsumerWidget {
  const ContractorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);

    // Reactive streams for both Sites and Tasks
    final projectsAsync = ref.watch(projectsStreamProvider);
    final tasksAsync = ref.watch(userTasksStreamProvider);

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              backgroundColor: colorScheme.surface,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('InfraVision',
                        style: textTheme.titleLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold)),
                    if (currentUser != null)
                      Text('Lead Contractor: ${currentUser.name}',
                          style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withOpacity(0.7))),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.notifications_outlined,
                      color: colorScheme.primary),
                  onPressed: () => context.push(AppRoutes.notifications),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DashboardHero(),
                    const SizedBox(height: 24),

                    // --- INTERACTIVE METRICS GRID ---
                    tasksAsync.when(
                      data: (tasks) {
                        final pending = tasks
                            .where((t) => t.status == TaskStatus.PENDING)
                            .length;
                        final blocked = tasks
                            .where((t) => t.status == TaskStatus.BLOCKED)
                            .length;
                        return Padding(
                          padding: AppSpacing.horizontalLg,
                          child: Row(
                            children: [
                              Expanded(
                                  child: _MetricCard(
                                      label: 'Pending',
                                      value: '$pending',
                                      icon: Icons.timer_outlined,
                                      color: Colors.orange)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: _MetricCard(
                                      label: 'Blocked',
                                      value: '$blocked',
                                      icon: Icons.block_flipped,
                                      color: Colors.red)),
                            ],
                          ),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),

                    const SizedBox(height: 32),
                    _SectionHeader(
                        title: 'My Assigned Sites', onViewAll: () {}),

                    // --- ASSIGNED PROJECTS ROW ---
                    SizedBox(
                      height: 160,
                      child: projectsAsync.when(
                        data: (projects) => projects.isEmpty
                            ? const _NoDataPlaceholder(
                                text: 'No sites assigned yet.')
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                itemCount: projects.length,
                                itemBuilder: (context, index) =>
                                    _AssignedProjectCard(
                                        project: projects[index]),
                              ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, s) => Center(child: Text('Error: $e')),
                      ),
                    ),

                    const SizedBox(height: 32),
                    _SectionHeader(title: 'Active Tasks', onViewAll: () {}),

                    // --- DETAILED TASK LIST ---
                    Padding(
                      padding: AppSpacing.horizontalLg,
                      child: tasksAsync.when(
                        data: (tasks) {
                          final activeTasks = tasks
                              .where((t) => t.status != TaskStatus.COMPLETED)
                              .toList();
                          return activeTasks.isEmpty
                              ? const _NoDataPlaceholder(
                                  text: 'All tasks completed!')
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: activeTasks.length,
                                  itemBuilder: (context, index) =>
                                      _TaskCard(task: activeTasks[index]),
                                );
                        },
                        loading: () => const _LoadingState(),
                        error: (e, s) => Text('Sync Error: $e'),
                      ),
                    ),
                    const SizedBox(height: 100),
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

// --- Specialized Internal Widgets ---

class _DashboardHero extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.horizontalLg,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          height: 160,
          width: double.infinity,
          color:
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.4),
          child: const Center(child: Icon(Icons.engineering, size: 60)),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MetricCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class _AssignedProjectCard extends StatelessWidget {
  final dynamic project;
  const _AssignedProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: InkWell(
          onTap: () => context.push('${AppRoutes.projectDetail}/${project.id}'),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_city, color: Colors.blue),
                const Spacer(),
                Text(project.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(project.city,
                    style: const TextStyle(fontSize: 10, color: Colors.grey)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                    value: project.progress / 100,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final dynamic task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
      ),
      child: InkWell(
        onTap: () => context.push('${AppRoutes.taskDetail}/${task.id}'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: AppSpacing.paddingMd,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  _PriorityBadge(priority: task.priority),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                task.description,
                style: textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onSurface.withOpacity(0.6)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Due: ${DateFormat('MMM dd').format(task.dueDate)}',
                    style: textTheme.labelSmall,
                  ),
                  Text(
                    '${task.progress.toInt()}%',
                    style: textTheme.labelSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: task.progress / 100,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final TaskPriority priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (priority) {
      case TaskPriority.LOW:
        color = Colors.blue;
        break;
      case TaskPriority.MEDIUM:
        color = Colors.orange;
        break;
      case TaskPriority.HIGH:
        color = Colors.deepOrange;
        break;
      case TaskPriority.CRITICAL:
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        priority.name,
        style:
            TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  const _SectionHeader({required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextButton(onPressed: onViewAll, child: const Text('See All')),
        ],
      ),
    );
  }
}

class _NoDataPlaceholder extends StatelessWidget {
  final String text;
  const _NoDataPlaceholder({required this.text});
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(text, style: const TextStyle(color: Colors.grey))));
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(50.0),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

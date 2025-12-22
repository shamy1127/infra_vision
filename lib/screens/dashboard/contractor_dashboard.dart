import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/screens/dashboard/builder_dashboard.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class ContractorDashboard extends ConsumerWidget {
  const ContractorDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final tasksAsync = ref.watch(FutureProvider((ref) async {
      if (currentUser != null) {
        return ref.read(taskServiceProvider).getTasksByAssignee(currentUser.id);
      }
      return [];
    }));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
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
                        'Welcome, ${currentUser.name.split(' ').first}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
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
              child: tasksAsync.when(
                data: (tasks) {
                  final todayTasks = tasks
                      .where((t) =>
                          t.status == TaskStatus.IN_PROGRESS ||
                          t.status == TaskStatus.PENDING)
                      .toList();

                  return Padding(
                    padding: AppSpacing.paddingLg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Image.asset(
                            'assets/images/Construction_workers_site_null_1766026028716.jpg',
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 160,
                              color: colorScheme.surfaceContainerHighest,
                              child: Icon(Icons.construction,
                                  size: 60, color: colorScheme.primary),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Today\'s Tasks',
                          style: textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (todayTasks.isEmpty)
                          Center(
                            child: Padding(
                              padding: AppSpacing.verticalXl,
                              child: Column(
                                children: [
                                  Icon(Icons.task_alt,
                                      size: 80,
                                      color: colorScheme.primary
                                          .withValues(alpha: 0.3)),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    'No pending tasks',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...todayTasks.map((task) => Container(
                                margin: const EdgeInsets.only(
                                    bottom: AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  border: Border.all(
                                    color: colorScheme.outline
                                        .withValues(alpha: 0.2),
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () => context.push(
                                      '${AppRoutes.taskDetail}/${task.id}'),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  child: Padding(
                                    padding: AppSpacing.paddingMd,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                task.title,
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _getPriorityColor(
                                                        task.priority)
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppRadius.sm),
                                              ),
                                              child: Text(
                                                task.priority.displayName,
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: _getPriorityColor(
                                                      task.priority),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        Text(
                                          task.description,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurface
                                                .withValues(alpha: 0.7),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today,
                                                size: 14,
                                                color: colorScheme.onSurface
                                                    .withValues(alpha: 0.6)),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Due: ${DateFormat('MMM dd, yyyy').format(task.dueDate)}',
                                              style:
                                                  textTheme.bodySmall?.copyWith(
                                                color: colorScheme.onSurface
                                                    .withValues(alpha: 0.6),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        LinearProgressIndicator(
                                          value: task.progress / 100,
                                          backgroundColor: colorScheme
                                              .surfaceContainerHighest,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  colorScheme.primary),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${task.progress.toInt()}% Complete',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                      ],
                    ),
                  );
                },
                loading: () => const Padding(
                  padding: AppSpacing.paddingXl,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) => Padding(
                  padding: AppSpacing.paddingLg,
                  child: Center(child: Text('Error loading tasks')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.LOW:
        return Colors.blue;
      case TaskPriority.MEDIUM:
        return Colors.orange;
      case TaskPriority.HIGH:
        return Colors.deepOrange;
      case TaskPriority.CRITICAL:
        return Colors.red;
    }
  }
}

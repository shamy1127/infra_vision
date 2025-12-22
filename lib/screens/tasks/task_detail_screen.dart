import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/screens/dashboard/builder_dashboard.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(FutureProvider((ref) async {
      return ref.read(taskServiceProvider).getTaskById(taskId);
    }));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Details'),
        backgroundColor: colorScheme.surface,
      ),
      body: taskAsync.when(
        data: (task) {
          if (task == null) return Center(child: Text('Task not found'));

          return SingleChildScrollView(
            padding: AppSpacing.paddingLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title,
                    style: textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        task.priority.displayName,
                        style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        task.status.displayName,
                        style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                LinearProgressIndicator(
                  value: task.progress / 100,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(colorScheme.primary),
                  minHeight: 8,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${task.progress.toInt()}% Complete',
                  style: textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Description',
                    style: textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.sm),
                Text(task.description,
                    style: textTheme.bodyLarge?.copyWith(height: 1.5)),
                const SizedBox(height: AppSpacing.xl),
                _DetailCard(
                  icon: Icons.calendar_today,
                  label: 'Due Date',
                  value: DateFormat('MMM dd, yyyy').format(task.dueDate),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailCard(
                  icon: Icons.person,
                  label: 'Assigned To',
                  value: 'User #${task.assignedTo}',
                ),
                const SizedBox(height: AppSpacing.sm),
                _DetailCard(
                  icon: Icons.person_outline,
                  label: 'Created By',
                  value: 'User #${task.createdBy}',
                ),
                if (task.comments.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text('Comments',
                      style: textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.md),
                  ...task.comments.map((comment) => Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        padding: AppSpacing.paddingMd,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: colorScheme.primary,
                                  radius: 16,
                                  child: Icon(Icons.person,
                                      size: 18, color: colorScheme.onPrimary),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(comment.userName,
                                          style: textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w600)),
                                      Text(
                                        DateFormat('MMM dd, yyyy HH:mm')
                                            .format(comment.createdAt),
                                        style: textTheme.bodySmall?.copyWith(
                                            color: colorScheme.onSurface
                                                .withValues(alpha: 0.6)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(comment.comment, style: textTheme.bodyMedium),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error loading task')),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailCard(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6))),
              Text(value,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

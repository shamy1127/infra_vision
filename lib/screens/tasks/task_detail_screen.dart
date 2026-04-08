import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/task_model.dart';
import 'package:infravision/providers/task_provider.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailStreamProvider(taskId));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Command Center'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: taskAsync.when(
        data: (task) {
          if (task == null) {
            return const Center(child: Text('Task record not found.'));
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: AppSpacing.paddingLg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(task, textTheme, colorScheme),
                const SizedBox(height: AppSpacing.xl),
                _buildProgressCard(task, ref, colorScheme, textTheme),
                const SizedBox(height: AppSpacing.xl),
                _buildChecklistSection(task, ref, colorScheme, textTheme),
                const SizedBox(height: AppSpacing.xl),
                Text('Description',
                    style: textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: AppSpacing.sm),
                Text(task.description,
                    style: textTheme.bodyLarge?.copyWith(
                        height: 1.5,
                        color: colorScheme.onSurface.withOpacity(0.8))),
                const SizedBox(height: AppSpacing.xl),
                _DetailCard(
                    icon: Icons.calendar_today_outlined,
                    label: 'Deadline',
                    value: DateFormat('MMMM dd, yyyy').format(task.dueDate)),
                const SizedBox(height: AppSpacing.sm),
                _DetailCard(
                    icon: Icons.assignment_ind_outlined,
                    label: 'Assigned Worker',
                    value: 'ID: ${task.assignedTo}'),
                const SizedBox(height: AppSpacing.xl),

                // --- Activity Log Section ---
                _buildCommentsSection(task, colorScheme, textTheme),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Sync Error: $error')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCommentSheet(context, ref, taskId),
        label: const Text('Add Log'),
        icon: const Icon(Icons.add_comment_outlined),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
    );
  }

  void _showAddCommentSheet(
      BuildContext context, WidgetRef ref, String taskId) {
    final controller = TextEditingController();
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Site Activity Log',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                  hintText: 'Describe progress or issues...',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md))),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary),
                onPressed: () async {
                  if (controller.text.isEmpty) return;
                  final user = ref.read(currentUserProvider);
                  final newComment = TaskComment(
                    id: const Uuid().v4(),
                    userId: user?.id ?? 'unknown',
                    userName: user?.name ?? 'Anonymous',
                    comment: controller.text.trim(),
                    createdAt: DateTime.now(),
                  );
                  await ref
                      .read(taskServiceProvider)
                      .addTaskComment(taskId, newComment);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('POST LOG'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistSection(TaskModel task, WidgetRef ref,
      ColorScheme colorScheme, TextTheme textTheme) {
    if (task.checklist.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Site Checklist',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: colorScheme.outline.withOpacity(0.1))),
          child: Column(
            children: List.generate(task.checklist.length, (index) {
              final item = task.checklist[index];
              return CheckboxListTile(
                title: Text(item.title,
                    style: TextStyle(
                        decoration:
                            item.isDone ? TextDecoration.lineThrough : null,
                        color: item.isDone
                            ? colorScheme.onSurface.withOpacity(0.5)
                            : null)),
                value: item.isDone,
                activeColor: colorScheme.primary,
                onChanged: (val) => ref
                    .read(taskServiceProvider)
                    .toggleChecklistItem(task.id, index, val!),
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text(
            'This will remove this task from the site records permanently. This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await ref.read(taskServiceProvider).deleteTask(taskId);
              if (context.mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
      TaskModel task, TextTheme textTheme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(task.title,
            style: textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            _Badge(
                label: task.priority.displayName,
                color: _getPriorityColor(task.priority)),
            const SizedBox(width: AppSpacing.sm),
            _Badge(
                label: task.status.displayName, color: colorScheme.secondary),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressCard(TaskModel task, WidgetRef ref,
      ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
                color: colorScheme.primary.withOpacity(0.05), blurRadius: 10)
          ]),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Completion Status',
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text('${task.progress.toInt()}%',
                  style: textTheme.headlineSmall?.copyWith(
                      color: colorScheme.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
              value: task.progress / 100,
              backgroundColor: colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
              minHeight: 12,
              borderRadius: BorderRadius.circular(10)),
          const SizedBox(height: AppSpacing.md),
          Slider(
            value: task.progress,
            min: 0,
            max: 100,
            activeColor: colorScheme.primary,
            onChanged: (val) {
              final updated =
                  task.copyWith(progress: val, updatedAt: DateTime.now());
              ref.read(taskServiceProvider).updateTask(updated);
            },
          ),
          Text('Slide to update on-site progress',
              style: textTheme.labelSmall
                  ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5))),
        ],
      ),
    );
  }

  Widget _buildCommentsSection(
      TaskModel task, ColorScheme colorScheme, TextTheme textTheme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Activity & System Logs',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: AppSpacing.md),
      if (task.comments.isEmpty)
        const Text('No activity logged yet.')
      else
        ...task.comments.map((comment) => _CommentTile(
            comment: comment, colorScheme: colorScheme, textTheme: textTheme)),
    ]);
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

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 12)));
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DetailCard(
      {required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
        padding: AppSpacing.paddingMd,
        decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Row(children: [
          Icon(icon, color: colorScheme.primary, size: 20),
          const SizedBox(width: AppSpacing.md),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurface.withOpacity(0.5))),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold))
          ])
        ]));
  }
}

class _CommentTile extends StatelessWidget {
  final TaskComment comment;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  const _CommentTile(
      {required this.comment,
      required this.colorScheme,
      required this.textTheme});

  @override
  Widget build(BuildContext context) {
    // Logic: Identify logs created by the system
    final isSystemLog = comment.comment.startsWith('SYSTEM LOG:');

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        // Highlight system logs with a distinct background
        color: isSystemLog
            ? Colors.blue.withOpacity(0.05)
            : colorScheme.surfaceContainerHighest.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: isSystemLog
            ? Border.all(color: Colors.blue.withOpacity(0.1))
            : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              radius: 14,
              backgroundColor: isSystemLog ? Colors.blue : colorScheme.primary,
              child: Icon(isSystemLog ? Icons.history : Icons.person,
                  size: 16, color: Colors.white)),
          const SizedBox(width: 8),
          Text(isSystemLog ? 'Automated Log' : comment.userName,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(DateFormat('MMM dd, HH:mm').format(comment.createdAt),
              style: textTheme.labelSmall
                  ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5)))
        ]),
        const SizedBox(height: 8),
        Text(comment.comment, style: textTheme.bodyMedium)
      ]),
    );
  }
}

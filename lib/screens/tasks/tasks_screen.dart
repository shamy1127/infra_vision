import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/task_model.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/task_provider.dart'; // Using the reactive stream provider
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  TaskStatus? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    // Watch the real-time stream of all tasks
    final tasksAsync = ref.watch(allTasksStreamProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Task Management',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Real-time Status Filter Bar
          _buildFilterBar(colorScheme),

          Expanded(
            child: tasksAsync.when(
              data: (tasks) {
                // Client-side filtering for immediate UI feedback
                final filteredTasks = _selectedStatus == null
                    ? tasks
                    : tasks.where((t) => t.status == _selectedStatus).toList();

                if (filteredTasks.isEmpty) {
                  return _EmptyTasksState(
                      colorScheme: colorScheme, textTheme: textTheme);
                }

                return ListView.builder(
                  padding: AppSpacing.paddingMd,
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) =>
                      _TaskListItem(task: filteredTasks[index]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Center(child: Text('Sync Error: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
            bottom: BorderSide(color: colorScheme.outline.withOpacity(0.1))),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            _FilterChip(
              label: 'All Tasks',
              selected: _selectedStatus == null,
              onSelected: () => setState(() => _selectedStatus = null),
            ),
            const SizedBox(width: AppSpacing.sm),
            ...TaskStatus.values.map((status) => Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: _FilterChip(
                    label: status.displayName,
                    selected: _selectedStatus == status,
                    onSelected: () => setState(() => _selectedStatus = status),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip(
      {required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      backgroundColor: colorScheme.surface,
      selectedColor: colorScheme.primary.withOpacity(0.15),
      checkmarkColor: colorScheme.primary,
      labelStyle: TextStyle(
        color: selected ? colorScheme.primary : colorScheme.onSurface,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        side: BorderSide(
            color: selected
                ? colorScheme.primary
                : colorScheme.outline.withOpacity(0.2)),
      ),
    );
  }
}

class _TaskListItem extends StatelessWidget {
  final TaskModel task;
  const _TaskListItem({required this.task});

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
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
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
                    child: Text(task.title,
                        style: textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  _PriorityBadge(priority: task.priority),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                task.description,
                style: textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(Icons.event_note_outlined,
                      size: 14, color: colorScheme.onSurface.withOpacity(0.5)),
                  const SizedBox(width: 4),
                  Text(
                    'Due: ${DateFormat('MMM dd, yyyy').format(task.dueDate)}',
                    style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.5)),
                  ),
                  const Spacer(),
                  _StatusBadge(status: task.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Progress',
                      style: textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  Text('${task.progress.toInt()}%',
                      style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: task.progress / 100,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                borderRadius: BorderRadius.circular(10),
                minHeight: 6,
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
    final color = _getPriorityColor(priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(priority.displayName,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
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

class _StatusBadge extends StatelessWidget {
  final TaskStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(status.displayName,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.PENDING:
        return Colors.blueGrey;
      case TaskStatus.IN_PROGRESS:
        return Colors.blue;
      case TaskStatus.BLOCKED:
        return Colors.red;
      case TaskStatus.COMPLETED:
        return Colors.green;
    }
  }
}

class _EmptyTasksState extends StatelessWidget {
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  const _EmptyTasksState({required this.colorScheme, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_turned_in_outlined,
              size: 80, color: colorScheme.primary.withOpacity(0.2)),
          const SizedBox(height: AppSpacing.md),
          Text('No tasks found in this category.',
              style: textTheme.titleMedium
                  ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5))),
        ],
      ),
    );
  }
}

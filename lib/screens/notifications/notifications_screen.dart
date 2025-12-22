import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/screens/dashboard/builder_dashboard.dart';
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(FutureProvider((ref) async {
      return ref.read(notificationServiceProvider).getAllNotifications();
    }));
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationServiceProvider).markAllAsRead();
              ref.invalidate(unreadNotificationsProvider);
            },
            child: Text('Mark all read',
                style: TextStyle(color: colorScheme.primary)),
          ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none,
                      size: 80,
                      color: colorScheme.primary.withValues(alpha: 0.3)),
                  const SizedBox(height: AppSpacing.md),
                  Text('No notifications',
                      style: textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: AppSpacing.paddingMd,
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: InkWell(
                  onTap: () async {
                    await ref
                        .read(notificationServiceProvider)
                        .markAsRead(notification.id);
                    if (notification.taskId != null) {
                      if (context.mounted)
                        context.push(
                            '${AppRoutes.taskDetail}/${notification.taskId}');
                    } else if (notification.projectId != null) {
                      if (context.mounted)
                        context.push(
                            '${AppRoutes.projectDetail}/${notification.projectId}');
                    }
                  },
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    padding: AppSpacing.paddingMd,
                    decoration: BoxDecoration(
                      color: notification.read
                          ? colorScheme.surface
                          : colorScheme.primaryContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                          color: colorScheme.outline.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _getTypeColor(notification.type)
                                .withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_getTypeIcon(notification.type),
                              color: _getTypeColor(notification.type),
                              size: 20),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(notification.title,
                                  style: textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(
                                notification.body,
                                style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.7)),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('MMM dd, yyyy HH:mm')
                                    .format(notification.createdAt),
                                style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.5)),
                              ),
                            ],
                          ),
                        ),
                        if (!notification.read)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Error loading notifications')),
      ),
    );
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.TASK_ASSIGNED:
        return Icons.assignment;
      case NotificationType.TASK_UPDATED:
        return Icons.update;
      case NotificationType.DOCUMENT_UPLOADED:
        return Icons.upload_file;
      case NotificationType.COMMENT_ADDED:
        return Icons.comment;
      case NotificationType.PROJECT_STATUS_CHANGED:
        return Icons.info;
    }
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.TASK_ASSIGNED:
        return Colors.blue;
      case NotificationType.TASK_UPDATED:
        return Colors.orange;
      case NotificationType.DOCUMENT_UPLOADED:
        return Colors.green;
      case NotificationType.COMMENT_ADDED:
        return Colors.purple;
      case NotificationType.PROJECT_STATUS_CHANGED:
        return Colors.teal;
    }
  }
}

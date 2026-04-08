import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/nav.dart';
import 'package:infravision/providers/auth_provider.dart';
import 'package:infravision/providers/notification_provider.dart'; // Using the stream provider
import 'package:infravision/theme.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watching the real-time stream of notifications
    final notificationsAsync = ref.watch(notificationsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        backgroundColor: colorScheme.surface,
        actions: [
          if (currentUser != null)
            TextButton(
              onPressed: () async {
                // Efficiently marks all unread as read in Firestore
                await ref
                    .read(notificationServiceProvider)
                    .markAllAsRead(currentUser.id);
              },
              child: Text('Mark all read',
                  style: TextStyle(
                      color: colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: notificationsAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return _EmptyNotifications(
                colorScheme: colorScheme, textTheme: textTheme);
          }

          return ListView.builder(
            padding: AppSpacing.paddingMd,
            physics: const BouncingScrollPhysics(),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return _NotificationItem(
                notification: notification,
                userId: currentUser?.id ?? '',
                colorScheme: colorScheme,
                textTheme: textTheme,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Sync Error: $error')),
      ),
    );
  }
}

// --- Specialized Sub-widgets for cleaner architecture ---

class _NotificationItem extends ConsumerWidget {
  final dynamic notification; // Refers to NotificationModel
  final String userId;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _NotificationItem({
    required this.notification,
    required this.userId,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        onTap: () async {
          // Update Firestore status
          await ref
              .read(notificationServiceProvider)
              .markAsRead(userId, notification.id);

          if (!context.mounted) return;

          // Context-aware deep linking
          if (notification.taskId != null) {
            context.push('${AppRoutes.taskDetail}/${notification.taskId}');
          } else if (notification.projectId != null) {
            context
                .push('${AppRoutes.projectDetail}/${notification.projectId}');
          }
        },
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: AppSpacing.paddingMd,
          decoration: BoxDecoration(
            color: notification.read
                ? colorScheme.surface
                : colorScheme.primaryContainer.withOpacity(0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: colorScheme.outline.withOpacity(0.1)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TypeIcon(type: notification.type),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(notification.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: notification.read
                              ? FontWeight.w500
                              : FontWeight.bold,
                        )),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatDate(notification.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.4)),
                    ),
                  ],
                ),
              ),
              if (!notification.read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                      color: colorScheme.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '${difference.inHours}h ago';
    return DateFormat('MMM dd, yyyy').format(date);
  }
}

class _TypeIcon extends StatelessWidget {
  final NotificationType type;
  const _TypeIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (type) {
      case NotificationType.TASK_ASSIGNED:
        icon = Icons.assignment_ind_outlined;
        color = Colors.blue;
        break;
      case NotificationType.TASK_UPDATED:
        icon = Icons.edit_calendar_outlined;
        color = Colors.orange;
        break;
      case NotificationType.DOCUMENT_UPLOADED:
        icon = Icons.file_present_outlined;
        color = Colors.green;
        break;
      case NotificationType.COMMENT_ADDED:
        icon = Icons.chat_bubble_outline;
        color = Colors.purple;
        break;
      case NotificationType.PROJECT_STATUS_CHANGED:
        icon = Icons.info_outline;
        color = Colors.teal;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  const _EmptyNotifications(
      {required this.colorScheme, required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined,
              size: 80, color: colorScheme.primary.withOpacity(0.2)),
          const SizedBox(height: AppSpacing.md),
          Text('All caught up!',
              style: textTheme.titleMedium
                  ?.copyWith(color: colorScheme.onSurface.withOpacity(0.5))),
        ],
      ),
    );
  }
}

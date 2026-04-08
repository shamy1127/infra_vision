import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/notification_model.dart';
import 'package:infravision/services/notification_service.dart';
import 'package:infravision/providers/auth_provider.dart';

/// Provider for the [NotificationService] instance.
final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

/// A StreamProvider that listens to all notifications for the currently logged-in user.
/// It automatically filters by the user's ID to ensure data privacy.
final notificationsProvider = StreamProvider<List<NotificationModel>>((ref) {
  final user = ref.watch(currentUserProvider);

  if (user == null)
    return Stream.value([]); // Return empty stream if no user is logged in

  return ref.read(notificationServiceProvider).getNotificationsStream(user.id);
});

/// A StreamProvider specifically for the "Unread Count" badge.
/// This allows the UI to update the notification bell icon badge in real-time.
final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final user = ref.watch(currentUserProvider);

  if (user == null) return Stream.value(0);

  return ref.read(notificationServiceProvider).getUnreadCountStream(user.id);
});

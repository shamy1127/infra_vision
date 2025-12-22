import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/notification_model.dart';
import 'package:infravision/services/notification_service.dart';

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

final notificationsProvider =
    FutureProvider<List<AppNotification>>((ref) async {
  return ref.read(notificationServiceProvider).getAllNotifications();
});

final unreadNotificationsProvider = FutureProvider<int>((ref) async {
  return ref.read(notificationServiceProvider).getUnreadCount();
});

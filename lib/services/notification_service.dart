import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/notification_model.dart';

class NotificationService {
  static const String _notificationsKey = 'notifications';

  Future<void> _initializeMockNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_notificationsKey);

    if (existing == null) {
      final mockNotifications = [
        NotificationModel(
          id: '1',
          title: 'New Task Assigned',
          body: 'Foundation Inspection has been assigned to you',
          type: NotificationType.TASK_ASSIGNED,
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          read: false,
          taskId: '1',
          projectId: '1',
        ),
        NotificationModel(
          id: '2',
          title: 'Task Updated',
          body: 'Steel Framework Installation deadline changed',
          type: NotificationType.TASK_UPDATED,
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          read: false,
          taskId: '2',
          projectId: '1',
        ),
        NotificationModel(
          id: '3',
          title: 'Document Uploaded',
          body: 'New building permit added to Skyline Towers',
          type: NotificationType.DOCUMENT_UPLOADED,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          read: true,
          projectId: '1',
        ),
      ];

      final json =
          jsonEncode(mockNotifications.map((n) => n.toJson()).toList());
      await prefs.setString(_notificationsKey, json);
    }
  }

  Future<List<NotificationModel>> getAllNotifications() async {
    try {
      await _initializeMockNotifications();
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_notificationsKey);

      if (json != null) {
        final List<dynamic> list = jsonDecode(json);
        return list.map((n) => NotificationModel.fromJson(n)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Get notifications error: $e');
      return [];
    }
  }

  Future<int> getUnreadCount() async {
    final notifications = await getAllNotifications();
    return notifications.where((n) => !n.read).length;
  }

  Future<void> markAsRead(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_notificationsKey);

      if (json != null) {
        List<dynamic> list = jsonDecode(json);
        final index = list.indexWhere((n) => n['id'] == id);
        if (index != -1) {
          list[index]['read'] = true;
          await prefs.setString(_notificationsKey, jsonEncode(list));
        }
      }
    } catch (e) {
      debugPrint('Mark as read error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_notificationsKey);

      if (json != null) {
        List<dynamic> list = jsonDecode(json);
        for (var notification in list) {
          notification['read'] = true;
        }
        await prefs.setString(_notificationsKey, jsonEncode(list));
      }
    } catch (e) {
      debugPrint('Mark all as read error: $e');
    }
  }

  Future<void> addNotification(NotificationModel notification) async {
    try {
      await _initializeMockNotifications();
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString(_notificationsKey);

      List<dynamic> list = [];
      if (json != null) {
        list = jsonDecode(json);
      }

      list.insert(0, notification.toJson());
      await prefs.setString(_notificationsKey, jsonEncode(list));
    } catch (e) {
      debugPrint('Add notification error: $e');
    }
  }
}

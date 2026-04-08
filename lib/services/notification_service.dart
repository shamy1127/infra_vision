import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:infravision/models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Returns a real-time stream of notifications for a specific user.
  /// Notifications are sorted by creation date (newest first).
  Stream<List<NotificationModel>> getNotificationsStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return NotificationModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream of the count of unread notifications.
  /// This is used for the badge on the navigation bar/app bar.
  Stream<int> getUnreadCountStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  /// Marks a specific notification as read.
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      debugPrint('Mark as read error: $e');
    }
  }

  /// Marks all unread notifications for a user as read using a Write Batch.
  /// Using a batch is more efficient than updating documents one by one.
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _db.batch();
      final unreadDocs = await _db
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('read', isEqualTo: false)
          .get();

      for (var doc in unreadDocs.docs) {
        batch.update(doc.reference, {'read': true});
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Mark all as read error: $e');
    }
  }

  /// Adds a notification to a specific user's notification sub-collection.
  Future<void> addNotification(
      String userId, NotificationModel notification) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notification.id.isEmpty ? null : notification.id)
          .set(notification.toMap());
    } catch (e) {
      debugPrint('Add notification error: $e');
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:infravision/core/enums.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool read;
  final String? taskId;
  final String? projectId;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    required this.read,
    this.taskId,
    this.projectId,
  });

  /// Converts model to a Map for Firestore.
  /// Uses [Timestamp] for precise chronological sorting in the UI.
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'createdAt': Timestamp.fromDate(createdAt),
        'read': read,
        'taskId': taskId,
        'projectId': projectId,
      };

  /// Factory for Firestore snapshots.
  /// Uses the robust [NotificationType.fromString] helper for enum safety.
  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) =>
      NotificationModel(
        id: docId,
        title: map['title'] as String? ?? 'New Notification',
        body: map['body'] as String? ?? '',
        type: NotificationType.fromString(map['type'] as String?),
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        read: map['read'] as bool? ?? false,
        taskId: map['taskId'] as String?,
        projectId: map['projectId'] as String?,
      );

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    DateTime? createdAt,
    bool? read,
    String? taskId,
    String? projectId,
  }) =>
      NotificationModel(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        type: type ?? this.type,
        createdAt: createdAt ?? this.createdAt,
        read: read ?? this.read,
        taskId: taskId ?? this.taskId,
        projectId: projectId ?? this.projectId,
      );
}

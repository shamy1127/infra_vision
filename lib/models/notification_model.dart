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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.name,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
        'taskId': taskId,
        'projectId': projectId,
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        type: NotificationType.values.firstWhere((e) => e.name == json['type']),
        createdAt: DateTime.parse(json['createdAt'] as String),
        read: json['read'] as bool,
        taskId: json['taskId'] as String?,
        projectId: json['projectId'] as String?,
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

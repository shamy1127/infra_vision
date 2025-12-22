import 'package:infravision/core/enums.dart';

class TaskModel {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final TaskPriority priority;
  final String assignedTo;
  final String createdBy;
  final DateTime dueDate;
  final TaskStatus status;
  final double progress;
  final List<String> attachments;
  final List<TaskComment> comments;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.priority,
    required this.assignedTo,
    required this.createdBy,
    required this.dueDate,
    required this.status,
    required this.progress,
    this.attachments = const [],
    this.comments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'description': description,
        'priority': priority.name,
        'assignedTo': assignedTo,
        'createdBy': createdBy,
        'dueDate': dueDate.toIso8601String(),
        'status': status.name,
        'progress': progress,
        'attachments': attachments,
        'comments': comments.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        priority:
            TaskPriority.values.firstWhere((e) => e.name == json['priority']),
        assignedTo: json['assignedTo'] as String,
        createdBy: json['createdBy'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        status: TaskStatus.values.firstWhere((e) => e.name == json['status']),
        progress: (json['progress'] as num).toDouble(),
        attachments: (json['attachments'] as List?)?.cast<String>() ?? [],
        comments: (json['comments'] as List?)
                ?.map((e) => TaskComment.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  TaskModel copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    TaskPriority? priority,
    String? assignedTo,
    String? createdBy,
    DateTime? dueDate,
    TaskStatus? status,
    double? progress,
    List<String>? attachments,
    List<TaskComment>? comments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      TaskModel(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        title: title ?? this.title,
        description: description ?? this.description,
        priority: priority ?? this.priority,
        assignedTo: assignedTo ?? this.assignedTo,
        createdBy: createdBy ?? this.createdBy,
        dueDate: dueDate ?? this.dueDate,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        attachments: attachments ?? this.attachments,
        comments: comments ?? this.comments,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class TaskComment {
  final String id;
  final String userId;
  final String userName;
  final String comment;
  final DateTime createdAt;

  TaskComment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
        id: json['id'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

import 'package:cloud_firestore/cloud_firestore.dart';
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
  final List<ChecklistItem> checklist; // FIXED: Added missing checklist field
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
    this.checklist = const [], // Initialized as empty
    this.comments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the task to a Map for Firestore.
  Map<String, dynamic> toMap() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'description': description,
        'priority': priority.name,
        'assignedTo': assignedTo,
        'createdBy': createdBy,
        'dueDate': Timestamp.fromDate(dueDate),
        'status': status.name,
        'progress': progress,
        'attachments': attachments,
        'checklist': checklist.map((e) => e.toMap()).toList(), // Map conversion
        'comments': comments.map((e) => e.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Factory constructor to parse Firestore snapshots safely.
  factory TaskModel.fromMap(Map<String, dynamic> map, String docId) =>
      TaskModel(
        id: docId,
        projectId: map['projectId'] as String? ?? '',
        title: map['title'] as String? ?? 'New Task',
        description: map['description'] as String? ?? '',
        priority: TaskPriority.fromString(map['priority'] as String?),
        assignedTo: map['assignedTo'] as String? ?? '',
        createdBy: map['createdBy'] as String? ?? '',
        dueDate: (map['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        status: TaskStatus.fromString(map['status'] as String?),
        progress: (map['progress'] as num? ?? 0.0).toDouble(),
        attachments: (map['attachments'] as List?)?.cast<String>() ?? [],
        checklist: (map['checklist'] as List?)
                ?.map((e) => ChecklistItem.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        comments: (map['comments'] as List?)
                ?.map((e) => TaskComment.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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
    List<ChecklistItem>? checklist,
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
        checklist: checklist ?? this.checklist,
        comments: comments ?? this.comments,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

/// Helper class for granular task progress tracking
class ChecklistItem {
  final String title;
  final bool isDone;

  ChecklistItem({required this.title, this.isDone = false});

  Map<String, dynamic> toMap() => {
        'title': title,
        'isDone': isDone,
      };

  factory ChecklistItem.fromMap(Map<String, dynamic> map) => ChecklistItem(
        title: map['title'] as String? ?? '',
        isDone: map['isDone'] as bool? ?? false,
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

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'comment': comment,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory TaskComment.fromMap(Map<String, dynamic> map) => TaskComment(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        userName: map['userName'] as String? ?? 'Unknown',
        comment: map['comment'] as String? ?? '',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

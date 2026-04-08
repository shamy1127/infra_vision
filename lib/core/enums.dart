import 'package:flutter/material.dart';

enum UserRole {
  BUILDER,
  CONTRACTOR,
  ADMIN;

  String get displayName {
    switch (this) {
      case UserRole.BUILDER:
        return 'Builder';
      case UserRole.CONTRACTOR:
        return 'Contractor';
      case UserRole.ADMIN:
        return 'Admin';
    }
  }

  /// Helper for Firestore to ensure we don't crash on bad data.
  /// Standardizes input to uppercase to match enum name properties.
  static UserRole fromString(String? role) {
    return UserRole.values.firstWhere(
      (e) => e.name == role?.toUpperCase(),
      orElse: () => UserRole.CONTRACTOR,
    );
  }
}

enum ProjectStatus {
  ONGOING,
  ON_HOLD,
  COMPLETED;

  String get displayName {
    switch (this) {
      case ProjectStatus.ONGOING:
        return 'Ongoing';
      case ProjectStatus.ON_HOLD:
        return 'On Hold';
      case ProjectStatus.COMPLETED:
        return 'Completed';
    }
  }

  /// Professional UI: Get color based on status
  Color get color {
    switch (this) {
      // FIX: Corrected typo 'stone' and fixed hex format to 0xFFFF9800
      case ProjectStatus.ONGOING:
        return const Color(0xFFFF9800);
      case ProjectStatus.ON_HOLD:
        return Colors.grey;
      case ProjectStatus.COMPLETED:
        return Colors.green;
    }
  }

  static ProjectStatus fromString(String? status) {
    return ProjectStatus.values.firstWhere(
      (e) => e.name == status?.toUpperCase(),
      orElse: () => ProjectStatus.ONGOING,
    );
  }
}

enum TaskStatus {
  PENDING,
  IN_PROGRESS,
  BLOCKED,
  COMPLETED;

  String get displayName {
    switch (this) {
      case TaskStatus.PENDING:
        return 'Pending';
      case TaskStatus.IN_PROGRESS:
        return 'In Progress';
      case TaskStatus.BLOCKED:
        return 'Blocked';
      case TaskStatus.COMPLETED:
        return 'Completed';
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.PENDING:
        return Colors.blueGrey;
      case TaskStatus.IN_PROGRESS:
        return const Color(0xFFFF9800);
      case TaskStatus.BLOCKED:
        return Colors.red;
      case TaskStatus.COMPLETED:
        return Colors.green;
    }
  }

  static TaskStatus fromString(String? status) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == status?.toUpperCase(),
      orElse: () => TaskStatus.PENDING,
    );
  }
}

enum TaskPriority {
  LOW,
  MEDIUM,
  HIGH,
  CRITICAL;

  String get displayName {
    switch (this) {
      case TaskPriority.LOW:
        return 'Low';
      case TaskPriority.MEDIUM:
        return 'Medium';
      case TaskPriority.HIGH:
        return 'High';
      case TaskPriority.CRITICAL:
        return 'Critical';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.LOW:
        return Colors.blue;
      case TaskPriority.MEDIUM:
        return Colors.amber; // Improved visibility for Medium
      case TaskPriority.HIGH:
        return Colors.orange;
      case TaskPriority.CRITICAL:
        return Colors.redAccent;
    }
  }

  static TaskPriority fromString(String? priority) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == priority?.toUpperCase(),
      orElse: () => TaskPriority.MEDIUM,
    );
  }
}

enum DocumentCategory {
  CONTRACT,
  DRAWING,
  APPROVAL,
  INVOICE,
  REPORT,
  OTHER;

  String get displayName {
    switch (this) {
      case DocumentCategory.CONTRACT:
        return 'Contract';
      case DocumentCategory.DRAWING:
        return 'Drawing';
      case DocumentCategory.APPROVAL:
        return 'Approval';
      case DocumentCategory.INVOICE:
        return 'Invoice';
      case DocumentCategory.REPORT:
        return 'Report';
      case DocumentCategory.OTHER:
        return 'Other';
    }
  }

  /// FIX: Removed default and implemented exhaustive switch for type safety.
  IconData get icon {
    switch (this) {
      case DocumentCategory.CONTRACT:
        return Icons.description;
      case DocumentCategory.DRAWING:
        return Icons.architecture;
      case DocumentCategory.APPROVAL:
        return Icons.verified;
      case DocumentCategory.INVOICE:
        return Icons.receipt_long;
      case DocumentCategory.REPORT:
        return Icons.assessment;
      case DocumentCategory.OTHER:
        return Icons.folder;
    }
  }

  static DocumentCategory fromString(String? category) {
    return DocumentCategory.values.firstWhere(
      (e) => e.name == category?.toUpperCase(),
      orElse: () => DocumentCategory.OTHER,
    );
  }
}

enum NotificationType {
  TASK_ASSIGNED,
  TASK_UPDATED,
  DOCUMENT_UPLOADED,
  COMMENT_ADDED,
  PROJECT_STATUS_CHANGED;

  String get displayName {
    switch (this) {
      case NotificationType.TASK_ASSIGNED:
        return 'Task Assigned';
      case NotificationType.TASK_UPDATED:
        return 'Task Updated';
      case NotificationType.DOCUMENT_UPLOADED:
        return 'Document Uploaded';
      case NotificationType.COMMENT_ADDED:
        return 'Comment Added';
      case NotificationType.PROJECT_STATUS_CHANGED:
        return 'Project Status Changed';
    }
  }

  static NotificationType fromString(String? type) {
    return NotificationType.values.firstWhere(
      (e) => e.name == type?.toUpperCase(),
      orElse: () => NotificationType.TASK_UPDATED,
    );
  }
}

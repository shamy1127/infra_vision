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
}

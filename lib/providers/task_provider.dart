import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/task_model.dart';
import 'package:infravision/services/task_service.dart';
import 'package:infravision/providers/auth_provider.dart';

/// Provider for the [TaskService] instance.
final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService();
});

/// A StreamProvider that listens to ALL tasks (typically for Admin/Builder view).
final allTasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  return ref.read(taskServiceProvider).getTasksStream();
});

/// A StreamProvider that listens ONLY to tasks assigned to the currently logged-in user.
/// This is the primary provider for the Contractor Dashboard.
final userTasksStreamProvider = StreamProvider<List<TaskModel>>((ref) {
  final currentUser = ref.watch(currentUserProvider);

  if (currentUser == null) return Stream.value([]);

  // Professional move: We filter at the Service level using Firestore queries,
  // which is much faster than fetching everything and filtering in Flutter.
  return ref.read(taskServiceProvider).getTasksByAssigneeStream(currentUser.id);
});

/// A StreamProvider for specific task details.
/// It listens for real-time updates to comments, progress, and attachments.
final taskDetailStreamProvider =
    StreamProvider.family<TaskModel?, String>((ref, taskId) {
  return ref.read(taskServiceProvider).getTaskByIdStream(taskId);
});

/// A Computed Provider to filter tasks by their Status (Pending, Completed, etc.)
/// This avoids unnecessary extra calls to Firestore.
final tasksByStatusProvider =
    Provider.family<List<TaskModel>, String>((ref, statusName) {
  // We watch the stream; if the stream updates, this filtered list updates automatically.
  final tasks = ref.watch(allTasksStreamProvider).value ?? [];

  if (statusName == 'ALL') return tasks;
  return tasks.where((t) => t.status.name == statusName).toList();
});

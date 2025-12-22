import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/task_model.dart';
import 'package:infravision/services/task_service.dart';
import 'package:infravision/providers/auth_provider.dart';

/// 🔹 Task Service Provider
final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService();
});

/// 🔹 All Tasks
final allTasksProvider = FutureProvider<List<TaskModel>>((ref) async {
  return ref.read(taskServiceProvider).getAllTasks();
});

/// 🔹 Tasks for current user
final userTasksProvider = FutureProvider<List<TaskModel>>((ref) async {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return [];

  final tasks = await ref.read(taskServiceProvider).getAllTasks();
  return tasks.where((t) => t.assignedTo == currentUser.id).toList();
});

/// 🔹 Task Detail
final taskDetailProvider =
    FutureProvider.family<TaskModel?, String>((ref, taskId) async {
  return ref.read(taskServiceProvider).getTaskById(taskId);
});

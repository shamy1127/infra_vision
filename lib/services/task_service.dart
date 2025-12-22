import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/task_model.dart';

class TaskService {
  static const String _tasksKey = 'tasks';

  Future<void> _initializeMockTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final existingTasks = prefs.getString(_tasksKey);

    if (existingTasks == null) {
      final mockTasks = [
        TaskModel(
          id: '1',
          projectId: '1',
          title: 'Foundation Inspection',
          description: 'Complete foundation inspection for Building A',
          priority: TaskPriority.HIGH,
          assignedTo: '2',
          createdBy: '1',
          dueDate: DateTime.now().add(const Duration(days: 2)),
          status: TaskStatus.IN_PROGRESS,
          progress: 60.0,
          attachments: [],
          comments: [
            TaskComment(
              id: '1',
              userId: '2',
              userName: 'Amit Patel',
              comment: 'Started inspection today morning',
              createdAt: DateTime.now().subtract(const Duration(hours: 2)),
            ),
          ],
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
          updatedAt: DateTime.now(),
        ),
        TaskModel(
          id: '2',
          projectId: '1',
          title: 'Steel Framework Installation',
          description: 'Install steel framework for floors 3-5',
          priority: TaskPriority.CRITICAL,
          assignedTo: '2',
          createdBy: '1',
          dueDate: DateTime.now().add(const Duration(days: 7)),
          status: TaskStatus.PENDING,
          progress: 0.0,
          attachments: [],
          comments: [],
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          updatedAt: DateTime.now(),
        ),
        TaskModel(
          id: '3',
          projectId: '2',
          title: 'Metro Platform Construction',
          description: 'Complete platform construction for Station 1',
          priority: TaskPriority.HIGH,
          assignedTo: '2',
          createdBy: '1',
          dueDate: DateTime.now().add(const Duration(days: 14)),
          status: TaskStatus.IN_PROGRESS,
          progress: 45.0,
          attachments: [],
          comments: [],
          createdAt: DateTime.now().subtract(const Duration(days: 10)),
          updatedAt: DateTime.now(),
        ),
        TaskModel(
          id: '4',
          projectId: '3',
          title: 'Final Electrical Inspection',
          description: 'Conduct final electrical safety inspection',
          priority: TaskPriority.MEDIUM,
          assignedTo: '2',
          createdBy: '1',
          dueDate: DateTime.now().add(const Duration(days: 3)),
          status: TaskStatus.COMPLETED,
          progress: 100.0,
          attachments: [],
          comments: [],
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];

      final tasksJson = jsonEncode(mockTasks.map((t) => t.toJson()).toList());
      await prefs.setString(_tasksKey, tasksJson);
    }
  }

  Future<List<TaskModel>> getAllTasks() async {
    try {
      await _initializeMockTasks();
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);

      if (tasksJson != null) {
        final List<dynamic> tasksList = jsonDecode(tasksJson);
        return tasksList.map((t) => TaskModel.fromJson(t)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Get all tasks error: $e');
      return [];
    }
  }

  Future<List<TaskModel>> getTasksByProject(String projectId) async {
    final tasks = await getAllTasks();
    return tasks.where((t) => t.projectId == projectId).toList();
  }

  Future<List<TaskModel>> getTasksByAssignee(String userId) async {
    final tasks = await getAllTasks();
    return tasks.where((t) => t.assignedTo == userId).toList();
  }

  Future<List<TaskModel>> getTasksByStatus(TaskStatus status) async {
    final tasks = await getAllTasks();
    return tasks.where((t) => t.status == status).toList();
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);

      if (tasksJson != null) {
        List<dynamic> tasksList = jsonDecode(tasksJson);
        final index = tasksList.indexWhere((t) => t['id'] == task.id);
        if (index != -1) {
          tasksList[index] = task.toJson();
          await prefs.setString(_tasksKey, jsonEncode(tasksList));
        }
      }
    } catch (e) {
      debugPrint('Update task error: $e');
    }
  }

  Future<void> addTask(TaskModel task) async {
    try {
      await _initializeMockTasks();
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);

      List<dynamic> tasksList = [];
      if (tasksJson != null) {
        tasksList = jsonDecode(tasksJson);
      }

      tasksList.add(task.toJson());
      await prefs.setString(_tasksKey, jsonEncode(tasksList));
    } catch (e) {
      debugPrint('Add task error: $e');
    }
  }

  Future<TaskModel?> getTaskById(String id) async {
    try {
      final tasks = await getAllTasks();
      return tasks.firstWhere((t) => t.id == id);
    } catch (e) {
      debugPrint('Get task by id error: $e');
      return null;
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Returns a real-time stream of ALL tasks.
  Stream<List<TaskModel>> getTasksStream() {
    return _db
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream of tasks for a specific project.
  Stream<List<TaskModel>> getTasksByProjectStream(String projectId) {
    return _db
        .collection('tasks')
        .where('projectId', isEqualTo: projectId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream of tasks assigned to a specific user.
  Stream<List<TaskModel>> getTasksByAssigneeStream(String userId) {
    return _db
        .collection('tasks')
        .where('assignedTo', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream for a single task's details and comments.
  Stream<TaskModel?> getTaskByIdStream(String id) {
    return _db.collection('tasks').doc(id).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return TaskModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  /// Adds a new task to Firestore.
  Future<void> addTask(TaskModel task) async {
    try {
      await _db.collection('tasks').doc(task.id).set(task.toMap());
    } catch (e) {
      debugPrint('Add task error: $e');
      rethrow;
    }
  }

  /// Updates an existing task (status, progress, or comments).
  Future<void> updateTask(TaskModel task) async {
    try {
      await _db.collection('tasks').doc(task.id).update(task.toMap());
    } catch (e) {
      debugPrint('Update task error: $e');
      rethrow;
    }
  }

  /// FIXED: Added missing method for permanent task removal.
  Future<void> deleteTask(String taskId) async {
    try {
      await _db.collection('tasks').doc(taskId).delete();
    } catch (e) {
      debugPrint('Delete task error: $e');
      rethrow;
    }
  }

  /// FIXED: Added missing method for granular checklist updates.
  /// This handles the logic for checking off site-specific requirements.
  Future<void> toggleChecklistItem(
      String taskId, int index, bool isDone) async {
    try {
      final docRef = _db.collection('tasks').doc(taskId);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        List<dynamic> checklist = snapshot.data()?['checklist'] ?? [];
        if (index < checklist.length) {
          checklist[index]['isDone'] = isDone;
          await docRef.update({
            'checklist': checklist,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      debugPrint('Toggle checklist error: $e');
    }
  }

  /// FIXED: Added missing method for site activity logs.
  /// Uses arrayUnion for efficient updates without reading the whole document.
  Future<void> addTaskComment(String taskId, TaskComment comment) async {
    try {
      await _db.collection('tasks').doc(taskId).update({
        'comments': FieldValue.arrayUnion([comment.toMap()]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Add comment error: $e');
      rethrow;
    }
  }

  /// One-time fetch for legacy support.
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final snapshot = await _db.collection('tasks').get();
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Get all tasks error: $e');
      return [];
    }
  }

  /// One-time fetch for a specific task by ID.
  Future<TaskModel?> getTaskById(String id) async {
    try {
      final doc = await _db.collection('tasks').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return TaskModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Get task by id error: $e');
      return null;
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/project_model.dart';

class ProjectService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Returns a real-time stream of EVERY project in the database.
  /// Used by the Admin Dashboard to monitor site assignments globally.
  Stream<List<ProjectModel>> getAllProjectsStream() {
    return _db
        .collection('projects')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProjectModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream of projects filtered by user role.
  Stream<List<ProjectModel>> getProjectsStream({
    required String userId,
    required UserRole role,
  }) {
    Query query = _db.collection('projects');

    if (role == UserRole.CONTRACTOR) {
      query = query.where('teamMemberIds', arrayContains: userId);
    } else if (role == UserRole.BUILDER) {
      query = query.where('ownerId', isEqualTo: userId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ProjectModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  /// Returns a real-time stream for a single project's details.
  Stream<ProjectModel?> getProjectByIdStream(String id) {
    return _db.collection('projects').doc(id).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return ProjectModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }

  /// Adds a new project to the Firestore collection.
  Future<void> addProject(ProjectModel project) async {
    try {
      await _db.collection('projects').doc(project.id).set(project.toMap());
    } catch (e) {
      debugPrint('Add project error: $e');
      rethrow;
    }
  }

  /// NEW: Finalizes the project handover.
  /// Updates status to COMPLETED and forces progress to 100%.
  /// This update is instantly visible to Builders, Contractors, and Admins.
  Future<void> completeProject(String projectId) async {
    try {
      await _db.collection('projects').doc(projectId).update({
        'status': ProjectStatus.COMPLETED.name,
        'progress': 100.0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Complete project error: $e');
      rethrow;
    }
  }

  /// Updates an existing project's full data.
  Future<void> updateProject(ProjectModel project) async {
    try {
      await _db.collection('projects').doc(project.id).update(project.toMap());
    } catch (e) {
      debugPrint('Update project error: $e');
      rethrow;
    }
  }

  /// Updates only the Project Status.
  Future<void> updateProjectStatus(String id, ProjectStatus status) async {
    try {
      await _db.collection('projects').doc(id).update({
        'status': status.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Status update error: $e');
      rethrow;
    }
  }

  /// Deletes a project and all associated tasks atomically.
  Future<void> deleteProject(String id) async {
    try {
      final batch = _db.batch();
      final projectRef = _db.collection('projects').doc(id);
      batch.delete(projectRef);

      final tasksSnapshot =
          await _db.collection('tasks').where('projectId', isEqualTo: id).get();

      for (var doc in tasksSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Permanent delete error: $e');
      rethrow;
    }
  }
}

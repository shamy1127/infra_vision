import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/services/project_service.dart';

/// Service provider
final projectServiceProvider = Provider<ProjectService>((ref) {
  return ProjectService();
});

/// Projects list provider
final projectsProvider = FutureProvider<List<ProjectModel>>((ref) {
  return ref.read(projectServiceProvider).getAllProjects();
});

/// Single project provider
final projectByIdProvider =
    FutureProvider.family<ProjectModel?, String>((ref, id) {
  return ref.read(projectServiceProvider).getProjectById(id);
});

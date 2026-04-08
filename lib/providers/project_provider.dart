import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/project_model.dart';
import 'package:infravision/services/project_service.dart';
import 'package:infravision/providers/auth_provider.dart';

/// Provider for the [ProjectService] instance.
final projectServiceProvider = Provider<ProjectService>((ref) {
  return ProjectService();
});

/// NEW: A StreamProvider for Admins to see EVERY project in the system.
/// This ignores user IDs and returns the global list of assignments.
final allProjectsProvider = StreamProvider<List<ProjectModel>>((ref) {
  final service = ref.read(projectServiceProvider);
  return service.getAllProjectsStream();
});

/// A StreamProvider that listens to the list of projects for the LOGGED-IN user.
/// Filters projects based on the user's specific role (Builder or Contractor).
final projectsStreamProvider = StreamProvider<List<ProjectModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  final service = ref.read(projectServiceProvider);

  if (user == null) return Stream.value([]);

  // Fetches projects where the user is a team member or the owner
  return service.getProjectsStream(userId: user.id, role: user.role);
});

/// A StreamProvider for a specific project's details.
/// Using .family allows you to pass a [projectId] dynamically.
final projectDetailProvider =
    StreamProvider.family<ProjectModel?, String>((ref, projectId) {
  return ref.read(projectServiceProvider).getProjectByIdStream(projectId);
});

/// A provider that filters projects based on their status (e.g., for the Map or Dashboard).
final filteredProjectsProvider =
    Provider.family<List<ProjectModel>, String>((ref, status) {
  final projects = ref.watch(projectsStreamProvider).value ?? [];
  if (status == 'ALL') return projects;

  return projects.where((p) => p.status.name == status).toList();
});

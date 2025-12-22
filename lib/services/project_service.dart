import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/project_model.dart';

class ProjectService {
  static const String _projectsKey = 'projects';

  Future<void> _initializeMockProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final existingProjects = prefs.getString(_projectsKey);

    if (existingProjects == null) {
      final mockProjects = [
        ProjectModel(
          id: '1',
          name: 'Skyline Towers Mumbai',
          address: 'Bandra West, Mumbai',
          city: 'Mumbai',
          state: 'Maharashtra',
          latitude: 19.0596,
          longitude: 72.8295,
          startDate: DateTime(2024, 1, 15),
          expectedCompletionDate: DateTime(2025, 12, 31),
          projectType: 'Residential Complex',
          status: ProjectStatus.ONGOING,
          progress: 65.0,
          ownerName: 'Skyline Properties Ltd',
          ownerPhone: '+91 22 2345 6789',
          ownerEmail: 'contact@skylineproperties.com',
          contractorCompany: 'BuildTech Solutions',
          contractorContact: '+91 98765 11111',
          bannerImageUrl:
              'assets/images/City_skyline_construction_cranes_null_1766026027830.jpg',
          galleryImages: [
            'assets/images/Building_construction_site_null_1766026030553.jpg',
            'assets/images/Modern_building_construction_null_1766026032537.jpg',
          ],
          teamMembers: [
            TeamMember(
                name: 'Suresh Menon',
                role: 'Project Manager',
                phone: '+91 98765 22222',
                email: 'suresh@buildtech.com'),
            TeamMember(
                name: 'Anjali Desai',
                role: 'Site Engineer',
                phone: '+91 98765 33333',
                email: 'anjali@buildtech.com'),
          ],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        ProjectModel(
          id: '2',
          name: 'Metro Station Complex Pune',
          address: 'Hinjewadi Phase 1, Pune',
          city: 'Pune',
          state: 'Maharashtra',
          latitude: 18.5912,
          longitude: 73.7389,
          startDate: DateTime(2024, 3, 1),
          expectedCompletionDate: DateTime(2026, 6, 30),
          projectType: 'Infrastructure',
          status: ProjectStatus.ONGOING,
          progress: 42.0,
          ownerName: 'Pune Metro Rail Corporation',
          ownerPhone: '+91 20 2789 4561',
          ownerEmail: 'info@punemetro.org',
          contractorCompany: 'InfraCore Engineering',
          contractorContact: '+91 98765 44444',
          bannerImageUrl:
              'assets/images/Construction_blueprint_architecture_null_1766026031486.jpg',
          galleryImages: [
            'assets/images/Building_construction_site_null_1766026030553.jpg',
          ],
          teamMembers: [
            TeamMember(
                name: 'Vikram Singh',
                role: 'Civil Engineer',
                phone: '+91 98765 55555',
                email: 'vikram@infracore.com'),
          ],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        ProjectModel(
          id: '3',
          name: 'Green Valley Township',
          address: 'Nashik Road, Nashik',
          city: 'Nashik',
          state: 'Maharashtra',
          latitude: 19.9975,
          longitude: 73.7898,
          startDate: DateTime(2023, 6, 1),
          expectedCompletionDate: DateTime(2024, 12, 31),
          projectType: 'Township',
          status: ProjectStatus.ONGOING,
          progress: 85.0,
          ownerName: 'Green Developers',
          ownerPhone: '+91 253 234 5678',
          ownerEmail: 'info@greendevelopers.com',
          contractorCompany: 'Premium Constructions',
          contractorContact: '+91 98765 66666',
          bannerImageUrl:
              'assets/images/Modern_building_construction_null_1766026032537.jpg',
          galleryImages: [],
          teamMembers: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        ProjectModel(
          id: '4',
          name: 'IT Park Bangalore',
          address: 'Whitefield, Bangalore',
          city: 'Bangalore',
          state: 'Karnataka',
          latitude: 12.9698,
          longitude: 77.7499,
          startDate: DateTime(2024, 2, 1),
          expectedCompletionDate: DateTime(2025, 8, 31),
          projectType: 'Commercial',
          status: ProjectStatus.ONGOING,
          progress: 55.0,
          ownerName: 'Tech Parks India',
          ownerPhone: '+91 80 4567 8901',
          ownerEmail: 'contact@techparks.in',
          contractorCompany: 'Modern Builders',
          contractorContact: '+91 98765 77777',
          bannerImageUrl:
              'assets/images/City_skyline_construction_cranes_null_1766026027830.jpg',
          galleryImages: [],
          teamMembers: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        ProjectModel(
          id: '5',
          name: 'Hospital Complex Delhi',
          address: 'Dwarka Sector 7, New Delhi',
          city: 'New Delhi',
          state: 'Delhi',
          latitude: 28.5921,
          longitude: 77.0460,
          startDate: DateTime(2024, 4, 1),
          expectedCompletionDate: DateTime(2026, 3, 31),
          projectType: 'Healthcare',
          status: ProjectStatus.ONGOING,
          progress: 30.0,
          ownerName: 'Delhi Health Services',
          ownerPhone: '+91 11 2345 6789',
          ownerEmail: 'info@delhihealth.gov.in',
          contractorCompany: 'MediConstruct',
          contractorContact: '+91 98765 88888',
          galleryImages: [],
          teamMembers: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        ProjectModel(
          id: '6',
          name: 'Smart City Project Ahmedabad',
          address: 'Sabarmati Riverfront, Ahmedabad',
          city: 'Ahmedabad',
          state: 'Gujarat',
          latitude: 23.0225,
          longitude: 72.5714,
          startDate: DateTime(2023, 1, 1),
          expectedCompletionDate: DateTime(2024, 6, 30),
          projectType: 'Smart City',
          status: ProjectStatus.COMPLETED,
          progress: 100.0,
          ownerName: 'Ahmedabad Municipal Corporation',
          ownerPhone: '+91 79 2550 6644',
          ownerEmail: 'smartcity@ahmedabad.gov.in',
          contractorCompany: 'Smart Solutions Ltd',
          contractorContact: '+91 98765 99999',
          galleryImages: [],
          teamMembers: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      final projectsJson =
          jsonEncode(mockProjects.map((p) => p.toJson()).toList());
      await prefs.setString(_projectsKey, projectsJson);
    }
  }

  Future<List<ProjectModel>> getAllProjects() async {
    try {
      await _initializeMockProjects();
      final prefs = await SharedPreferences.getInstance();
      final projectsJson = prefs.getString(_projectsKey);

      if (projectsJson != null) {
        final List<dynamic> projectsList = jsonDecode(projectsJson);
        return projectsList.map((p) => ProjectModel.fromJson(p)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Get all projects error: $e');
      return [];
    }
  }

  Future<ProjectModel?> getProjectById(String id) async {
    try {
      final projects = await getAllProjects();
      return projects.firstWhere((p) => p.id == id);
    } catch (e) {
      debugPrint('Get project by id error: $e');
      return null;
    }
  }

  Future<List<ProjectModel>> getProjectsByStatus(ProjectStatus status) async {
    final projects = await getAllProjects();
    return projects.where((p) => p.status == status).toList();
  }

  Future<List<ProjectModel>> getProjectsByState(String state) async {
    final projects = await getAllProjects();
    return projects.where((p) => p.state == state).toList();
  }

  Future<void> updateProject(ProjectModel project) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final projectsJson = prefs.getString(_projectsKey);

      if (projectsJson != null) {
        List<dynamic> projectsList = jsonDecode(projectsJson);
        final index = projectsList.indexWhere((p) => p['id'] == project.id);
        if (index != -1) {
          projectsList[index] = project.toJson();
          await prefs.setString(_projectsKey, jsonEncode(projectsList));
        }
      }
    } catch (e) {
      debugPrint('Update project error: $e');
    }
  }

  Future<void> addProject(ProjectModel project) async {
    try {
      await _initializeMockProjects();
      final prefs = await SharedPreferences.getInstance();
      final projectsJson = prefs.getString(_projectsKey);

      List<dynamic> projectsList = [];
      if (projectsJson != null) {
        projectsList = jsonDecode(projectsJson);
      }

      projectsList.add(project.toJson());
      await prefs.setString(_projectsKey, jsonEncode(projectsList));
    } catch (e) {
      debugPrint('Add project error: $e');
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:infravision/core/enums.dart';

class ProjectModel {
  final String id;
  final String name;
  final String address;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final DateTime startDate;
  final DateTime expectedCompletionDate;
  final String projectType;
  final ProjectStatus status;
  final double progress;

  // SECURITY FIELDS: Critical for filtering in ProjectService
  final String ownerId;
  final List<String> teamMemberIds;

  final String ownerName;
  final String ownerPhone;
  final String ownerEmail;
  final String contractorCompany;
  final String contractorContact;
  final String? bannerImageUrl;
  final List<String> galleryImages;
  final List<TeamMember> teamMembers;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    required this.startDate,
    required this.expectedCompletionDate,
    required this.projectType,
    required this.status,
    required this.progress,
    required this.ownerId, // Added
    required this.teamMemberIds, // Added
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerEmail,
    required this.contractorCompany,
    required this.contractorContact,
    this.bannerImageUrl,
    this.galleryImages = const [],
    this.teamMembers = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the project into a Map for Firestore storage.
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'address': address,
        'city': city,
        'state': state,
        'latitude': latitude,
        'longitude': longitude,
        'startDate': Timestamp.fromDate(startDate),
        'expectedCompletionDate': Timestamp.fromDate(expectedCompletionDate),
        'projectType': projectType,
        'status': status.name,
        'progress': progress,
        'ownerId': ownerId, // Map entry added
        'teamMemberIds': teamMemberIds, // Map entry added
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'ownerEmail': ownerEmail,
        'contractorCompany': contractorCompany,
        'contractorContact': contractorContact,
        'bannerImageUrl': bannerImageUrl,
        'galleryImages': galleryImages,
        'teamMembers': teamMembers.map((e) => e.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Factory constructor to parse Firestore snapshots safely.
  factory ProjectModel.fromMap(Map<String, dynamic> map, String docId) =>
      ProjectModel(
        id: docId,
        name: map['name'] as String? ?? 'New Project',
        address: map['address'] as String? ?? '',
        city: map['city'] as String? ?? '',
        state: map['state'] as String? ?? '',
        latitude: (map['latitude'] as num? ?? 0.0).toDouble(),
        longitude: (map['longitude'] as num? ?? 0.0).toDouble(),
        startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        expectedCompletionDate:
            (map['expectedCompletionDate'] as Timestamp?)?.toDate() ??
                DateTime.now(),
        projectType: map['projectType'] as String? ?? 'General',
        status: ProjectStatus.fromString(map['status'] as String?),
        progress: (map['progress'] as num? ?? 0.0).toDouble(),
        ownerId: map['ownerId'] as String? ?? '', // Parse added field
        teamMemberIds:
            List<String>.from(map['teamMemberIds'] ?? []), // Parse added field
        ownerName: map['ownerName'] as String? ?? '',
        ownerPhone: map['ownerPhone'] as String? ?? '',
        ownerEmail: map['ownerEmail'] as String? ?? '',
        contractorCompany: map['contractorCompany'] as String? ?? '',
        contractorContact: map['contractorContact'] as String? ?? '',
        bannerImageUrl: map['bannerImageUrl'] as String?,
        galleryImages: (map['galleryImages'] as List?)?.cast<String>() ?? [],
        teamMembers: (map['teamMembers'] as List?)
                ?.map((e) => TeamMember.fromMap(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  ProjectModel copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
    DateTime? startDate,
    DateTime? expectedCompletionDate,
    String? projectType,
    ProjectStatus? status,
    double? progress,
    String? ownerId,
    List<String>? teamMemberIds,
    String? ownerName,
    String? ownerPhone,
    String? ownerEmail,
    String? contractorCompany,
    String? contractorContact,
    String? bannerImageUrl,
    List<String>? galleryImages,
    List<TeamMember>? teamMembers,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      ProjectModel(
        id: id ?? this.id,
        name: name ?? this.name,
        address: address ?? this.address,
        city: city ?? this.city,
        state: state ?? this.state,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        startDate: startDate ?? this.startDate,
        expectedCompletionDate:
            expectedCompletionDate ?? this.expectedCompletionDate,
        projectType: projectType ?? this.projectType,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        ownerId: ownerId ?? this.ownerId,
        teamMemberIds: teamMemberIds ?? this.teamMemberIds,
        ownerName: ownerName ?? this.ownerName,
        ownerPhone: ownerPhone ?? this.ownerPhone,
        ownerEmail: ownerEmail ?? this.ownerEmail,
        contractorCompany: contractorCompany ?? this.contractorCompany,
        contractorContact: contractorContact ?? this.contractorContact,
        bannerImageUrl: bannerImageUrl ?? this.bannerImageUrl,
        galleryImages: galleryImages ?? this.galleryImages,
        teamMembers: teamMembers ?? this.teamMembers,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class TeamMember {
  final String name;
  final String role;
  final String phone;
  final String email;

  TeamMember({
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'role': role,
        'phone': phone,
        'email': email,
      };

  factory TeamMember.fromMap(Map<String, dynamic> map) => TeamMember(
        name: map['name'] as String? ?? '',
        role: map['role'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        email: map['email'] as String? ?? '',
      );
}

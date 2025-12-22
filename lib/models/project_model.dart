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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'city': city,
        'state': state,
        'latitude': latitude,
        'longitude': longitude,
        'startDate': startDate.toIso8601String(),
        'expectedCompletionDate': expectedCompletionDate.toIso8601String(),
        'projectType': projectType,
        'status': status.name,
        'progress': progress,
        'ownerName': ownerName,
        'ownerPhone': ownerPhone,
        'ownerEmail': ownerEmail,
        'contractorCompany': contractorCompany,
        'contractorContact': contractorContact,
        'bannerImageUrl': bannerImageUrl,
        'galleryImages': galleryImages,
        'teamMembers': teamMembers.map((e) => e.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ProjectModel.fromJson(Map<String, dynamic> json) => ProjectModel(
        id: json['id'] as String,
        name: json['name'] as String,
        address: json['address'] as String,
        city: json['city'] as String,
        state: json['state'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        startDate: DateTime.parse(json['startDate'] as String),
        expectedCompletionDate:
            DateTime.parse(json['expectedCompletionDate'] as String),
        projectType: json['projectType'] as String,
        status:
            ProjectStatus.values.firstWhere((e) => e.name == json['status']),
        progress: (json['progress'] as num).toDouble(),
        ownerName: json['ownerName'] as String,
        ownerPhone: json['ownerPhone'] as String,
        ownerEmail: json['ownerEmail'] as String,
        contractorCompany: json['contractorCompany'] as String,
        contractorContact: json['contractorContact'] as String,
        bannerImageUrl: json['bannerImageUrl'] as String?,
        galleryImages: (json['galleryImages'] as List?)?.cast<String>() ?? [],
        teamMembers: (json['teamMembers'] as List?)
                ?.map((e) => TeamMember.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [],
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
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

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'phone': phone,
        'email': email,
      };

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
        name: json['name'] as String,
        role: json['role'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
      );
}

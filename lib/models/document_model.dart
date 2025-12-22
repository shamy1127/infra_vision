import 'package:infravision/core/enums.dart';

class DocumentModel {
  final String id;
  final String projectId;
  final String name;
  final DocumentCategory category;
  final String version;
  final String uploadedBy;
  final DateTime uploadedAt;
  final String fileUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  DocumentModel({
    required this.id,
    required this.projectId,
    required this.name,
    required this.category,
    required this.version,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.fileUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'category': category.name,
        'version': version,
        'uploadedBy': uploadedBy,
        'uploadedAt': uploadedAt.toIso8601String(),
        'fileUrl': fileUrl,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DocumentModel.fromJson(Map<String, dynamic> json) => DocumentModel(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        name: json['name'] as String,
        category: DocumentCategory.values
            .firstWhere((e) => e.name == json['category']),
        version: json['version'] as String,
        uploadedBy: json['uploadedBy'] as String,
        uploadedAt: DateTime.parse(json['uploadedAt'] as String),
        fileUrl: json['fileUrl'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  DocumentModel copyWith({
    String? id,
    String? projectId,
    String? name,
    DocumentCategory? category,
    String? version,
    String? uploadedBy,
    DateTime? uploadedAt,
    String? fileUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      DocumentModel(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        name: name ?? this.name,
        category: category ?? this.category,
        version: version ?? this.version,
        uploadedBy: uploadedBy ?? this.uploadedBy,
        uploadedAt: uploadedAt ?? this.uploadedAt,
        fileUrl: fileUrl ?? this.fileUrl,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

import 'package:cloud_firestore/cloud_firestore.dart';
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

  /// Converts the model to a Map for Firestore.
  /// Uses [FieldValue.serverTimestamp()] for updates to ensure server-side time accuracy.
  Map<String, dynamic> toMap() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'category': category.name,
        'version': version,
        'uploadedBy': uploadedBy,
        'uploadedAt': Timestamp.fromDate(uploadedAt),
        'fileUrl': fileUrl,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue
            .serverTimestamp(), // Ensures the DB records the exact update time
      };

  /// Factory constructor for Firestore.
  /// Handles the conversion of Firestore [Timestamp] to Dart [DateTime].
  factory DocumentModel.fromMap(Map<String, dynamic> map, String docId) =>
      DocumentModel(
        id: docId, // Usually passed from the DocumentSnapshot ID
        projectId: map['projectId'] as String? ?? '',
        name: map['name'] as String? ?? 'Unnamed Document',
        category: DocumentCategory.fromString(map['category'] as String?),
        version: map['version'] as String? ?? '1.0.0',
        uploadedBy: map['uploadedBy'] as String? ?? '',
        uploadedAt:
            (map['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        fileUrl: map['fileUrl'] as String? ?? '',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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

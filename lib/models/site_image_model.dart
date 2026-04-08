import 'package:cloud_firestore/cloud_firestore.dart';

class SiteImageModel {
  final String id;
  final String projectId;
  final String imageUrl;
  final String caption;
  final String? linkedTaskId;
  final DateTime captureDate;
  final String uploadedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  SiteImageModel({
    required this.id,
    required this.projectId,
    required this.imageUrl,
    required this.caption,
    this.linkedTaskId,
    required this.captureDate,
    required this.uploadedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the model into a Map for Firestore storage.
  /// Uses [Timestamp] for date fields to enable native server-side sorting.
  Map<String, dynamic> toMap() => {
        'id': id,
        'projectId': projectId,
        'imageUrl': imageUrl,
        'caption': caption,
        'linkedTaskId': linkedTaskId,
        'captureDate': Timestamp.fromDate(captureDate),
        'uploadedBy': uploadedBy,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': FieldValue.serverTimestamp(), // Ensures audit-log accuracy
      };

  /// Factory constructor to parse Firestore snapshots safely.
  /// Converts Firestore [Timestamp] back to Dart [DateTime].
  factory SiteImageModel.fromMap(Map<String, dynamic> map, String docId) =>
      SiteImageModel(
        id: docId,
        projectId: map['projectId'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
        caption: map['caption'] as String? ?? '',
        linkedTaskId: map['linkedTaskId'] as String?,
        captureDate:
            (map['captureDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
        uploadedBy: map['uploadedBy'] as String? ?? '',
        createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  SiteImageModel copyWith({
    String? id,
    String? projectId,
    String? imageUrl,
    String? caption,
    String? linkedTaskId,
    DateTime? captureDate,
    String? uploadedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      SiteImageModel(
        id: id ?? this.id,
        projectId: projectId ?? this.projectId,
        imageUrl: imageUrl ?? this.imageUrl,
        caption: caption ?? this.caption,
        linkedTaskId: linkedTaskId ?? this.linkedTaskId,
        captureDate: captureDate ?? this.captureDate,
        uploadedBy: uploadedBy ?? this.uploadedBy,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

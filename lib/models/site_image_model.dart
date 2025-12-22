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

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'imageUrl': imageUrl,
        'caption': caption,
        'linkedTaskId': linkedTaskId,
        'captureDate': captureDate.toIso8601String(),
        'uploadedBy': uploadedBy,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SiteImageModel.fromJson(Map<String, dynamic> json) => SiteImageModel(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        imageUrl: json['imageUrl'] as String,
        caption: json['caption'] as String,
        linkedTaskId: json['linkedTaskId'] as String?,
        captureDate: DateTime.parse(json['captureDate'] as String),
        uploadedBy: json['uploadedBy'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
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

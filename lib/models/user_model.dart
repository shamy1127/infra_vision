import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:infravision/core/enums.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Converts the model into a Map for Firestore storage.
  /// Standardizes role storage as a String (e.g., 'ADMIN', 'BUILDER').
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name, // Saves as 'ADMIN', 'BUILDER', or 'CONTRACTOR'
        'avatarUrl': avatarUrl,
        'createdAt': Timestamp.fromDate(createdAt),
        // serverTimestamp ensures the DB clock is used for consistency
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Factory constructor to create a UserModel from a Firestore DocumentMap.
  /// Uses UserRole.fromString to safely handle 'ADMIN' data.
  factory UserModel.fromMap(Map<String, dynamic> map, String docId) {
    // Helper to handle both Timestamp and null for updatedAt
    DateTime parseDate(dynamic field) {
      if (field is Timestamp) return field.toDate();
      return DateTime.now(); // Fallback for local cache or null
    }

    return UserModel(
      id: docId,
      name: map['name'] as String? ?? 'New User',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: UserRole.fromString(map['role'] as String?),
      avatarUrl: map['avatarUrl'] as String?,
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      UserModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

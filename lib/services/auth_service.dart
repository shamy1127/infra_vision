import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Stream to listen for login/logout events for the Auth Gate.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Logs in the user and fetches their profile from Firestore.
  Future<UserModel?> login(String email, String password) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return await _getUserProfile(credential.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Login Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('General Login Error: $e');
      return null;
    }
  }

  /// NEW: Added the 'register' method used by AdminSignupScreen.
  /// This bridges the gap between the UI call and the signup logic.
  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String phone = 'ADMIN-INTERNAL', // Default placeholder for Admin
  }) async {
    return await signup(
      name: name,
      email: email,
      password: password,
      phone: phone,
      role: role,
    );
  }

  /// Registers a new user (Builder, Contractor, or Admin).
  /// Creates a corresponding profile document in the Firestore 'users' collection.
  Future<UserModel?> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
  }) async {
    try {
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final now = DateTime.now();
        final newUser = UserModel(
          id: credential.user!.uid,
          name: name,
          email: email,
          phone: phone,
          role: role,
          createdAt: now,
          updatedAt: now,
        );

        // Store user profile in Firestore
        await _db.collection('users').doc(newUser.id).set(newUser.toMap());
        return newUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Signup Error: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('General Signup Error: $e');
      return null;
    }
  }

  /// Fetches registered users with the CONTRACTOR role.
  /// Used by Builders in the AddProjectScreen to assign sites to companies.
  Future<List<UserModel>> getAvailableContractors() async {
    try {
      final querySnapshot = await _db
          .collection('users')
          .where('role', isEqualTo: UserRole.CONTRACTOR.name)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Error fetching contractors for assignment: $e');
      return [];
    }
  }

  /// Retrieves the currently logged-in user's profile from Firestore.
  Future<UserModel?> getCurrentUser() async {
    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        return await _getUserProfile(firebaseUser.uid);
      }
      return null;
    } catch (e) {
      debugPrint('Get Current User Error: $e');
      return null;
    }
  }

  /// Helper method to fetch and parse Firestore user documents.
  Future<UserModel?> _getUserProfile(String uid) async {
    try {
      final DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
    }
    return null;
  }

  /// Logs the user out of the Firebase session.
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Logout Error: $e');
      rethrow;
    }
  }

  /// Updates the user's profile in Firestore.
  Future<void> updateUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.id).update(user.toMap());
    } catch (e) {
      debugPrint('Update User Error: $e');
      rethrow;
    }
  }

  /// Fetches all users (typically for Admin management screens).
  Future<List<UserModel>> getAllUsers() async {
    try {
      final querySnapshot = await _db.collection('users').get();
      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Get All Users Error: $e');
      return [];
    }
  }
}

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/user_model.dart';
import 'package:infravision/services/auth_service.dart';
import 'package:infravision/core/enums.dart';

/// Provider for the [AuthService] instance.
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// A StreamProvider that listens to Firebase Auth state changes.
/// This is used by the Router to determine if a user is logged in.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// The main Notifier for handling User Profile and Role-based state.
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserModel?>(() => AuthNotifier());

/// Global provider to easily access the current user's data across the app.
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authNotifierProvider).value;
});

class AuthNotifier extends AsyncNotifier<UserModel?> {
  late AuthService _authService;
  StreamSubscription<User?>? _authSubscription;

  @override
  Future<UserModel?> build() async {
    _authService = ref.read(authServiceProvider);

    // Set up a listener to the Firebase Auth Stream.
    // When the Firebase User changes, we automatically re-fetch the Firestore Profile.
    _authSubscription?.cancel();
    _authSubscription =
        FirebaseAuth.instance.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser != null) {
        final profile = await _authService.getCurrentUser();
        state = AsyncValue.data(profile);
      } else {
        state = const AsyncValue.data(null);
      }
    });

    // Initial build: fetch the user profile if already logged in.
    return await _authService.getCurrentUser();
  }

  /// Handles user login. If successful, it updates the state with the Firestore profile.
  Future<bool> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.login(email, password);
      if (user != null) {
        state = AsyncValue.data(user);
        return true;
      }
      state = const AsyncValue.data(null);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Handles new user registration for Builders and Contractors.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
    UserRole role = UserRole.CONTRACTOR,
  }) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.signup(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
      );
      if (user != null) {
        state = AsyncValue.data(user);
        return true;
      }
      state = const AsyncValue.data(null);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// NEW: Specialized registration for Administrative accounts.
  /// This is used by the AdminSignupScreen to create Global Monitors.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    state = const AsyncValue.loading();
    try {
      // Logic: Call AuthService to create the specialized role doc
      final user = await _authService.signup(
        name: name,
        email: email,
        password: password,
        phone: 'ADMIN-INTERNAL', // Standardizing admin "phone" field
        role: role,
      );

      if (user != null) {
        state = AsyncValue.data(user);
        return true;
      }
      state = const AsyncValue.data(null);
      return false;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      return false;
    }
  }

  /// Clears the local state and signs out of Firebase.
  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  /// Updates the profile in Firestore and refreshes the local state.
  Future<void> updateProfile(UserModel user) async {
    try {
      await _authService.updateUser(user);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/models/user_model.dart';
import 'package:infravision/services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider =
    AsyncNotifierProvider<AuthNotifier, UserModel?>(() => AuthNotifier());

final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authStateProvider).value;
});

class AuthNotifier extends AsyncNotifier<UserModel?> {
  late AuthService _authService;

  @override
  Future<UserModel?> build() async {
    _authService = ref.read(authServiceProvider);
    return await _authService.getCurrentUser();
  }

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

  Future<bool> signup(
      String name, String email, String password, String phone) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.signup(name, email, password, phone);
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

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  Future<void> updateProfile(UserModel user) async {
    try {
      await _authService.updateUser(user);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

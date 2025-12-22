import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:infravision/core/enums.dart';
import 'package:infravision/models/user_model.dart';

class AuthService {
  static const String _userKey = 'current_user';
  static const String _usersKey = 'all_users';
  final _uuid = const Uuid();

  Future<void> _initializeMockUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final existingUsers = prefs.getString(_usersKey);

    if (existingUsers == null) {
      final mockUsers = [
        UserModel(
          id: '1',
          name: 'Rajesh Kumar',
          email: 'builder@infravision.com',
          phone: '+91 98765 43210',
          role: UserRole.BUILDER,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        UserModel(
          id: '2',
          name: 'Amit Patel',
          email: 'contractor@infravision.com',
          phone: '+91 98765 43211',
          role: UserRole.CONTRACTOR,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        UserModel(
          id: '3',
          name: 'Priya Sharma',
          email: 'admin@infravision.com',
          phone: '+91 98765 43212',
          role: UserRole.ADMIN,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      ];

      final usersJson = jsonEncode(mockUsers.map((u) => u.toJson()).toList());
      await prefs.setString(_usersKey, usersJson);
    }
  }

  Future<UserModel?> login(String email, String password) async {
    try {
      await _initializeMockUsers();
      await Future.delayed(const Duration(milliseconds: 800));

      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);

      if (usersJson != null) {
        final List<dynamic> usersList = jsonDecode(usersJson);
        final user = usersList.firstWhere(
          (u) => u['email'] == email,
          orElse: () => null,
        );

        if (user != null) {
          final userModel = UserModel.fromJson(user);
          await prefs.setString(_userKey, jsonEncode(userModel.toJson()));
          return userModel;
        }
      }
      return null;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    }
  }

  Future<UserModel?> signup(
      String name, String email, String password, String phone) async {
    try {
      await _initializeMockUsers();
      await Future.delayed(const Duration(milliseconds: 800));

      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);

      List<dynamic> usersList = [];
      if (usersJson != null) {
        usersList = jsonDecode(usersJson);
      }

      final newUser = UserModel(
        id: _uuid.v4(),
        name: name,
        email: email,
        phone: phone,
        role: UserRole.CONTRACTOR,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      usersList.add(newUser.toJson());
      await prefs.setString(_usersKey, jsonEncode(usersList));
      await prefs.setString(_userKey, jsonEncode(newUser.toJson()));

      return newUser;
    } catch (e) {
      debugPrint('Signup error: $e');
      return null;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        return UserModel.fromJson(jsonDecode(userJson));
      }
      return null;
    } catch (e) {
      debugPrint('Get current user error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));

      final usersJson = prefs.getString(_usersKey);
      if (usersJson != null) {
        List<dynamic> usersList = jsonDecode(usersJson);
        final index = usersList.indexWhere((u) => u['id'] == user.id);
        if (index != -1) {
          usersList[index] = user.toJson();
          await prefs.setString(_usersKey, jsonEncode(usersList));
        }
      }
    } catch (e) {
      debugPrint('Update user error: $e');
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      await _initializeMockUsers();
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);

      if (usersJson != null) {
        final List<dynamic> usersList = jsonDecode(usersJson);
        return usersList.map((u) => UserModel.fromJson(u)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Get all users error: $e');
      return [];
    }
  }
}

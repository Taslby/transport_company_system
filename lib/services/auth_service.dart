import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

enum AuthResult {
  success,
  invalidCredentials,
  emailAlreadyExists,
  invalidInput,
}

class AuthResponse {
  const AuthResponse(this.result, {this.user});

  final AuthResult result;
  final AppUser? user;
}

class AuthService {
  static const _storageKey = 'transport_company_users_json';
  static const _seedAssetPath = 'assets/data/users.json';

  const AuthService();

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers();
    AppUser? matchingUser;

    for (final user in users) {
      if (user.email.toLowerCase() == normalizedEmail &&
          user.password == password) {
        matchingUser = user;
        break;
      }
    }

    if (matchingUser == null) {
      return const AuthResponse(AuthResult.invalidCredentials);
    }

    return AuthResponse(AuthResult.success, user: matchingUser);
  }

  Future<AuthResponse> createAccount({
    required String fullName,
    required String companyName,
    required String email,
    required String password,
  }) async {
    final normalizedName = fullName.trim();
    final normalizedCompany = companyName.trim();
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedName.isEmpty ||
        normalizedCompany.isEmpty ||
        normalizedEmail.isEmpty ||
        password.trim().isEmpty) {
      return const AuthResponse(AuthResult.invalidInput);
    }

    final users = await _loadUsers();
    final emailExists = users.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );

    if (emailExists) {
      return const AuthResponse(AuthResult.emailAlreadyExists);
    }

    final newUser = AppUser(
      fullName: normalizedName,
      companyName: normalizedCompany,
      email: normalizedEmail,
      password: password,
      role: AppRole.customer,
      status: 'pending',
      createdAt: DateTime.now().toUtc(),
    );

    await _saveUsers([...users, newUser]);
    return AuthResponse(AuthResult.success, user: newUser);
  }

  Future<List<AppUser>> _loadUsers() async {
    final preferences = await SharedPreferences.getInstance();
    final storedUsersJson = preferences.getString(_storageKey);
    final seedUsersJson = await rootBundle.loadString(_seedAssetPath);
    final seedUsers = _parseUsers(seedUsersJson);

    if (storedUsersJson != null && storedUsersJson.isNotEmpty) {
      final storedUsers = _parseUsers(storedUsersJson);
      final mergedUsers = _mergeSeedUsers(storedUsers, seedUsers);

      if (mergedUsers.length != storedUsers.length) {
        await _saveUsers(mergedUsers);
      }

      return mergedUsers;
    }

    await preferences.setString(_storageKey, seedUsersJson);
    return seedUsers;
  }

  Future<void> _saveUsers(List<AppUser> users) async {
    final preferences = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'users': users.map((user) => user.toJson()).toList(),
    });

    await preferences.setString(_storageKey, payload);
  }

  List<AppUser> _parseUsers(String source) {
    final decoded = jsonDecode(source) as Map<String, Object?>;
    final users = decoded['users'] as List<Object?>? ?? [];

    return users
        .whereType<Map<String, Object?>>()
        .map(AppUser.fromJson)
        .toList();
  }

  List<AppUser> _mergeSeedUsers(
    List<AppUser> storedUsers,
    List<AppUser> seedUsers,
  ) {
    final usersByEmail = <String, AppUser>{
      for (final user in storedUsers) user.email.toLowerCase(): user,
    };

    for (final seedUser in seedUsers) {
      usersByEmail[seedUser.email.toLowerCase()] = seedUser;
    }

    return usersByEmail.values.toList();
  }
}

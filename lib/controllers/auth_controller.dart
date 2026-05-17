import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_user.dart';
import '../services/auth_storage/auth_storage.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final controller = AuthController();
  controller.restoreSession();
  return controller;
});

class AuthState {
  final List<AuthUser> registeredUsers;
  final AuthUser? currentUser;

  const AuthState({required this.registeredUsers, required this.currentUser});

  const AuthState.initial()
      : registeredUsers = const [],
        currentUser = null;

  bool get isLoggedIn => currentUser != null;
  bool get hasAccounts => registeredUsers.isNotEmpty;
}

class AuthController extends StateNotifier<AuthState> {
  AuthController() : super(const AuthState.initial());

  final AuthStorage _storage = createAuthStorage();

  Future<void> restoreSession() async {
    final rawState = await _storage.read();

    if (rawState == null || rawState.isEmpty) {
      state = const AuthState.initial();
      return;
    }

    final decoded = jsonDecode(rawState);
    if (decoded is! Map<String, dynamic>) {
      state = const AuthState.initial();
      return;
    }

    final usersPayload = decoded['users'];
    final users = (usersPayload is List ? usersPayload : const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(AuthUser.fromJson)
        .toList(growable: false);
    final sessionEmail = (decoded['sessionEmail'] ?? '').toString().trim().toLowerCase();

    AuthUser? current;
    if (sessionEmail.isNotEmpty) {
      for (final user in users) {
        if (user.email.toLowerCase() == sessionEmail) {
          current = user;
          break;
        }
      }
    }

    state = AuthState(
      registeredUsers: users,
      currentUser: current,
    );
  }

  Future<void> _persistState() async {
    final serializedUsers = state.registeredUsers.map((user) => user.toJson()).toList(growable: false);
    final currentEmail = state.currentUser?.email.trim().toLowerCase();

    final payload = jsonEncode({
      'users': serializedUsers,
      'sessionEmail': currentEmail ?? '',
    });
    await _storage.write(payload);
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPassword = password.trim();

    if (normalizedName.isEmpty) {
      return 'Nama wajib diisi.';
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Email tidak valid.';
    }
    if (normalizedPassword.length < 6) {
      return 'Password minimal 6 karakter.';
    }

    final existingAccount = state.registeredUsers.any((account) => account.email.toLowerCase() == normalizedEmail);
    if (existingAccount) {
      return 'Email sudah terdaftar. Silakan login.';
    }

    final newUser = AuthUser(
      name: normalizedName,
      email: normalizedEmail,
      password: normalizedPassword,
      createdAt: DateTime.now(),
    );

    state = AuthState(
      registeredUsers: [...state.registeredUsers, newUser],
      currentUser: newUser,
    );
    await _persistState();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPassword = password.trim();

    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return 'Email tidak valid.';
    }
    if (normalizedPassword.isEmpty) {
      return 'Password wajib diisi.';
    }

    final matches = state.registeredUsers.where((account) => account.email.toLowerCase() == normalizedEmail).toList(growable: false);
    if (matches.isEmpty) {
      return 'Akun belum ada. Silakan daftar dulu.';
    }

    final user = matches.first;
    if (user.password != normalizedPassword) {
      return 'Password salah.';
    }

    state = AuthState(
      registeredUsers: state.registeredUsers,
      currentUser: user,
    );
    await _persistState();
    return null;
  }

  Future<void> logout() async {
    state = AuthState(
      registeredUsers: state.registeredUsers,
      currentUser: null,
    );
    await _persistState();
  }
}

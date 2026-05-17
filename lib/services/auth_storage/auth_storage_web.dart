// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'auth_storage.dart';

class _WebAuthStorage implements AuthStorage {
  static const String _key = 'kino_auth_state';

  @override
  Future<void> clear() async {
    html.window.localStorage.remove(_key);
  }

  @override
  Future<String?> read() async {
    return html.window.localStorage[_key];
  }

  @override
  Future<void> write(String value) async {
    html.window.localStorage[_key] = value;
  }
}

AuthStorage createAuthStorageImpl() => _WebAuthStorage();

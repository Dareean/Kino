import 'dart:io';

import 'auth_storage.dart';

class _IoAuthStorage implements AuthStorage {
  static final File _stateFile = File('${Directory.systemTemp.path}${Platform.pathSeparator}kino_auth_state.json');

  @override
  Future<void> clear() async {
    if (await _stateFile.exists()) {
      await _stateFile.delete();
    }
  }

  @override
  Future<String?> read() async {
    if (!await _stateFile.exists()) {
      return null;
    }

    return _stateFile.readAsString();
  }

  @override
  Future<void> write(String value) async {
    await _stateFile.writeAsString(value, flush: true);
  }
}

AuthStorage createAuthStorageImpl() => _IoAuthStorage();

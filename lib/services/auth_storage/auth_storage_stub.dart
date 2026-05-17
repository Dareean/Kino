import 'auth_storage.dart';

String? _memoryValue;

class _InMemoryAuthStorage implements AuthStorage {
  @override
  Future<void> clear() async {
    _memoryValue = null;
  }

  @override
  Future<String?> read() async {
    return _memoryValue;
  }

  @override
  Future<void> write(String value) async {
    _memoryValue = value;
  }
}

AuthStorage createAuthStorageImpl() => _InMemoryAuthStorage();

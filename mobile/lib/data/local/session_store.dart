import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants.dart';

/// Token sesi hanya disimpan di secure storage (PRD 4.4 & aturan agen 12).
class SessionStore {
  SessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: AppConstants.tokenStorageKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: AppConstants.tokenStorageKey, value: token);

  Future<void> clearToken() =>
      _storage.delete(key: AppConstants.tokenStorageKey);

  Future<bool> hasToken() async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }
}

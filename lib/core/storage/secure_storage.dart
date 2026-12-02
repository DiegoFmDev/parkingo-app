import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'parkingo_token';
  static const _pendingKey = 'parkingo_pending_email';
  static Future<void> savePendingEmail(String email) => _storage.write(key: _pendingKey, value: email);
  static Future<String?> getPendingEmail() => _storage.read(key: _pendingKey);
  static Future<void> clearPendingEmail() => _storage.delete(key: _pendingKey);

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
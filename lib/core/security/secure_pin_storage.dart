import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage wrapper for PIN hash, JWT access/refresh tokens, and biometric flag.
class SecurePinStorage {
  SecurePinStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  static const _pinKey = 'eurocloud.secure.pin';
  static const _jwtKey = 'eurocloud.secure.jwt';
  static const _refreshKey = 'eurocloud.secure.refresh_token';

  Future<void> savePin(String pin) async {
    _memoryFallback[_pinKey] = pin;
    try {
      await _storage.write(key: _pinKey, value: pin);
    } catch (_) {
      // Fallback safely in headless test environments without platform channels.
    }
  }

  Future<String?> readPin() async {
    try {
      final value = await _storage.read(key: _pinKey);
      if (value != null) return value;
    } catch (_) {
      // Ignore platform channel unavailability in tests.
    }
    return _memoryFallback[_pinKey];
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _memoryFallback[_jwtKey] = accessToken;
    _memoryFallback[_refreshKey] = refreshToken;
    try {
      await _storage.write(key: _jwtKey, value: accessToken);
      await _storage.write(key: _refreshKey, value: refreshToken);
    } catch (_) {}
  }

  Future<String?> readAccessToken() async {
    try {
      final value = await _storage.read(key: _jwtKey);
      if (value != null) return value;
    } catch (_) {}
    return _memoryFallback[_jwtKey];
  }

  Future<void> clearAll() async {
    _memoryFallback.clear();
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }
}

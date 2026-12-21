import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan token API di penyimpanan aman perangkat (Keystore Android).
class TokenStorage {
  const TokenStorage();

  static const _key = 'auth_token';
  static const _storage = FlutterSecureStorage();

  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (_) {
      return null; // storage rusak = anggap belum login
    }
  }

  Future<void> write(String token) async {
    try {
      await _storage.write(key: _key, value: token);
    } catch (_) {
      // Gagal menyimpan: login tetap jalan, hanya tidak diingat.
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
import 'dart:async';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/auth_user_model.dart';
import 'auth_session.dart';

class AuthService {
  AuthService({ApiClient? api, AuthSession? session})
      : _api = api ?? ApiClient.instance,
        _session = session ?? AuthSession.instance;

  final ApiClient _api;
  final AuthSession _session;

  static const _formatSalah = ApiException('Format respons server tidak sesuai.');

  /// Melempar [ApiException] dengan pesan siap tampil jika gagal.
  Future<AuthUser> login({
    required String username,
    required String password,
    required bool remember,
  }) async {
    final json = await _api.post('/login', body: {
      'username': username.trim(),
      'password': password,
      'device_name': 'mobile', // TODO: ganti nama perangkat asli (opsional)
    });

    try {
      final token = json['token'] as String;
      final user = AuthUser.fromJson(json['user'] as Map<String, dynamic>);
      await _session.signIn(token: token, user: user, remember: remember);
      return user;
    } on TypeError {
      throw _formatSalah;
    }
  }

  /// Coba pulihkan sesi dari token tersimpan.
  /// - true  : token valid, user sudah dimuat.
  /// - false : tidak ada token / token sudah tidak berlaku.
  /// Melempar [ApiException] jika server tidak terjangkau (token tetap disimpan).
  Future<bool> restoreSession() async {
    final saved = await _session.readSavedToken();
    if (saved == null) return false;

    _api.token = saved;
    try {
      final json = await _api.get('/profile');
      final user = AuthUser.fromJson(json['data'] as Map<String, dynamic>);
      _session.setUser(user);
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        await _session.signOut();
        return false;
      }
      _api.token = null;
      rethrow;
    } on TypeError {
      _api.token = null;
      throw _formatSalah;
    }
  }

  /// Keluar lokal langsung; pencabutan token di server dilakukan di latar belakang.
  Future<void> logout() async {
    final token = _api.token;
    await _session.signOut();
    if (token != null) unawaited(_revokeToken(token));
  }

  Future<void> _revokeToken(String token) async {
    try {
      await _api.post('/logout', tokenOverride: token);
    } on ApiException catch (_) {
      // TODO: coba ulang nanti jika gagal (token masih aktif di server).
    }
  }
}
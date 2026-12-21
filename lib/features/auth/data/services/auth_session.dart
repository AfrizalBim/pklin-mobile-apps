import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../models/auth_user_model.dart';

/// Menyimpan user yang sedang login dan mengatur token di ApiClient.
class AuthSession {
  AuthSession._();
  static final AuthSession instance = AuthSession._();

  final _tokens = const TokenStorage();
  AuthUser? _user;

  AuthUser? get user => _user;

  Future<String?> readSavedToken() => _tokens.read();

  /// [remember] true = token disimpan, sesi bertahan setelah aplikasi ditutup.
  Future<void> signIn({
    required String token,
    required AuthUser user,
    required bool remember,
  }) async {
    ApiClient.instance.token = token;
    _user = user;
    if (remember) {
      await _tokens.write(token);
    } else {
      await _tokens.clear();
    }
  }

  void setUser(AuthUser user) => _user = user;

  Future<void> signOut() async {
    ApiClient.instance.token = null;
    _user = null;
    await _tokens.clear();
  }
}
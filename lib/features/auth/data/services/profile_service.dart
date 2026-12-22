import 'package:file_picker/file_picker.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import 'auth_session.dart';

/// Ganti foto profil siswa. Foto disimpan di server (storage Laravel),
/// perangkat tidak menyimpan salinannya.
/// Semua method melempar [ApiException] dengan pesan siap tampil.
class ProfileService {
  ProfileService({ApiClient? api, AuthSession? session})
      : _api = api ?? ApiClient.instance,
        _session = session ?? AuthSession.instance;

  final ApiClient _api;
  final AuthSession _session;

  static const ekstensiDiizinkan = ['jpg', 'jpeg', 'png'];
  static const maksBytes = 5 * 1024 * 1024; // 5 MB, sama dengan batas server

  /// Membuka pemilih gambar. Mengembalikan path file, atau null jika dibatalkan.
  Future<String?> pilihFoto() async {
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(type: FileType.image);
    } catch (_) {
      throw const ApiException('Pemilih foto tidak dapat dibuka. Coba lagi.');
    }
    if (file == null) return null;

    final path = file.path;
    if (path == null) throw const ApiException('Foto tidak dapat dibaca.');

    final ekstensi = (file.extension ?? '').toLowerCase();
    if (!ekstensiDiizinkan.contains(ekstensi)) {
      throw const ApiException('Format foto harus JPG atau PNG.');
    }

    final ukuran = file.lengthSync() ?? await file.length();
    if (ukuran == null) {
      throw const ApiException('Ukuran foto tidak dapat dibaca.');
    }
    if (ukuran > maksBytes) {
      throw const ApiException('Ukuran foto maksimal 5 MB.');
    }

    return path;
  }

  /// Unggah foto, lalu perbarui data sesi supaya tampilan ikut berganti.
  /// Mengembalikan URL foto baru.
  Future<String> uploadFoto(String path) async {
    final json = await _api.postMultipart(
      '/profile/foto',
      files: {'foto': path},
    );

    final url = json['foto_url'];
    if (url is! String) {
      throw const ApiException('Format respons server tidak sesuai.');
    }

    final user = _session.user;
    final siswa = user?.siswa;
    if (user != null && siswa != null) {
      _session.setUser(user.copyWith(siswa: siswa.copyWith(fotoUrl: url)));
    }
    return url;
  }

    /// Hapus foto profil di server; tampilan kembali ke placeholder.
  Future<void> hapusFoto() async {
    await _api.delete('/profile/foto');

    final user = _session.user;
    final siswa = user?.siswa;
    if (user != null && siswa != null) {
      _session.setUser(user.copyWith(siswa: siswa.withFoto(null)));
    }
  }

  /// Hapus salinan sementara dari pemilih file.
  Future<void> bersihkanSementara() async {
    try {
      await FilePicker.clearTemporaryFiles();
    } catch (_) {}
  }
}
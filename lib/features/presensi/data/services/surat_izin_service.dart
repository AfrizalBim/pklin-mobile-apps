import 'package:file_picker/file_picker.dart';
import '../models/surat_izin_model.dart';

class SuratIzinException implements Exception {
  const SuratIzinException(this.pesan);
  final String pesan;
}

class SuratIzinService {
  const SuratIzinService();

  static const ekstensiDiizinkan = ['pdf', 'jpg', 'jpeg', 'png'];
  static const maksBytes = 5 * 1024 * 1024; // 5 MB

  /// Membuka pemilih file sistem. Null = dibatalkan pengguna.
  /// Melempar [SuratIzinException] jika file tidak memenuhi syarat.
  Future<SuratIzin?> pilih() async {
    PlatformFile? file;
    try {
      file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ekstensiDiizinkan,
      );
    } catch (_) {
      throw const SuratIzinException(
        'Pemilih file tidak dapat dibuka. Coba lagi.',
      );
    }
    if (file == null) return null;

    final path = file.path;
    if (path == null) {
      throw const SuratIzinException('File tidak dapat dibaca.');
    }

    final ekstensi = (file.extension ?? '').toLowerCase();
    if (!ekstensiDiizinkan.contains(ekstensi)) {
      throw const SuratIzinException('Format file harus PDF, JPG, atau PNG.');
    }

    final ukuran = file.lengthSync() ?? await file.length();
    if (ukuran == null) {
      throw const SuratIzinException('Ukuran file tidak dapat dibaca.');
    }
    if (ukuran > maksBytes) {
      throw const SuratIzinException('Ukuran file maksimal 5 MB.');
    }

    // TODO: setelah surat terkirim, bersihkan file sementara dengan
    // FilePicker.clearTemporaryFiles().
    return SuratIzin(path: path, nama: file.name, ukuranBytes: ukuran);
  }
}
import '../../../../core/network/api_client.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../models/lokasi_presensi_model.dart';
import '../models/surat_izin_model.dart';

/// Mengunggah presensi ke server. Foto dan surat disimpan di storage Laravel;
/// perangkat tidak menyimpan arsip apa pun.
/// Semua method melempar ApiException (pesan siap tampil) jika gagal.
class PresensiService {
  PresensiService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Kirim pertama hari itu dicatat sebagai masuk, kirim kedua sebagai pulang
  /// (ditentukan server). Mengembalikan pesan sukses dari server.
  Future<String> kirimHadir({
    required String fotoPath,
    required LokasiPresensi lokasi,
    String? catatan,
  }) async {
    final json = await _api.postMultipart(
      '/presensi',
      fields: {
        'status': 'hadir',
        'latitude': lokasi.latitude.toString(),
        'longitude': lokasi.longitude.toString(),
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      },
      files: {'foto': fotoPath},
    );
    return _pesan(json);
  }

  /// [status] harus [StatusPresensi.izin] atau [StatusPresensi.sakit].
  Future<String> kirimIzin({
    required SuratIzin surat,
    required StatusPresensi status,
    String? catatan,
  }) async {
    final json = await _api.postMultipart(
      '/presensi',
      fields: {
        'status': status.name,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      },
      files: {'surat': surat.path},
    );
    return _pesan(json);
  }

  String _pesan(Map<String, dynamic> json) {
    final pesan = json['message'];
    return pesan is String ? pesan : 'Presensi terkirim';
  }
}
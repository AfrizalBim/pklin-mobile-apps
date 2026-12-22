import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/kegiatan_model.dart';

class KegiatanService {
  KegiatanService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  static const _formatSalah = ApiException('Format respons server tidak sesuai.');

  Future<List<KegiatanModel>> ambil({int? limit}) async {
    final query = limit == null ? '' : '?limit=$limit';
    final json = await _api.get('/kegiatan$query');
    try {
      return (json['data'] as List)
          .map((e) => KegiatanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError {
      throw _formatSalah;
    } on FormatException {
      throw _formatSalah;
    }
  }

  Future<void> tambah(KegiatanModel item) async {
    await _api.post('/kegiatan', body: _body(item));
  }

  Future<void> ubah(int id, KegiatanModel item) async {
    await _api.put('/kegiatan/$id', body: _body(item));
  }

  Future<void> hapus(int id) async {
    await _api.delete('/kegiatan/$id');
  }

  Map<String, dynamic> _body(KegiatanModel item) =>
      {'isi_kegiatan': item.nama, 'jam_kegiatan': item.jam};
}
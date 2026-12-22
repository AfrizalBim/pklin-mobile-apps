import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/presensi_model.dart';

class RiwayatService {
  RiwayatService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  static const _formatSalah = ApiException('Format respons server tidak sesuai.');

  Future<List<PresensiModel>> ambil(DateTime bulan) async {
    final param = '${bulan.year}-${bulan.month.toString().padLeft(2, '0')}';
    final json = await _api.get('/riwayat?bulan=$param');
    try {
      return (json['data'] as List)
          .map((e) => PresensiModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError {
      throw _formatSalah;
    } on FormatException {
      throw _formatSalah;
    } on ArgumentError {
      throw _formatSalah;
    }
  }
}
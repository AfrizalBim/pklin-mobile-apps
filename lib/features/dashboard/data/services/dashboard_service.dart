import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../models/ringkasan_dashboard_model.dart';

class DashboardService {
  DashboardService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  final ApiClient _api;

  /// Melempar [ApiException] dengan pesan siap tampil jika gagal.
  Future<RingkasanDashboardModel> ambilRingkasan() async {
    final json = await _api.get('/dashboard');

    try {
      return RingkasanDashboardModel.fromJson(
        json['data'] as Map<String, dynamic>,
      );
    } on TypeError {
      throw const ApiException('Format respons server tidak sesuai.');
    }
  }
}
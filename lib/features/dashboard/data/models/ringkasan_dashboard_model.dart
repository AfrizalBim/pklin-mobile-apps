import '../../../auth/data/models/aturan_model.dart';
import 'rekap_presensi_model.dart';

/// Respons GET /api/dashboard: rekap presensi + aturan jam kerja.
class RingkasanDashboardModel {
  const RingkasanDashboardModel({required this.rekap, this.aturan});

  final RekapPresensiModel rekap;

  /// Aturan hari ini (atau hari masuk berikutnya). Null = jadwal belum diatur.
  final AturanModel? aturan;

  factory RingkasanDashboardModel.fromJson(Map<String, dynamic> json) {
    final aturan = json['aturan'];

    return RingkasanDashboardModel(
      rekap: RekapPresensiModel.fromJson(json['rekap'] as Map<String, dynamic>),
      aturan: aturan is Map<String, dynamic> ? AturanModel.fromJson(aturan) : null,
    );
  }
}
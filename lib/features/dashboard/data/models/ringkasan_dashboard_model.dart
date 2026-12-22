import 'akses_presensi_model.dart';
import '../../../auth/data/models/aturan_model.dart';
import 'rekap_presensi_model.dart';

/// Respons GET /api/dashboard: rekap presensi + aturan jam kerja.
class RingkasanDashboardModel {
  const RingkasanDashboardModel({required this.rekap, this.aturan, this.presensi});

  final RekapPresensiModel rekap;

  /// Aturan hari ini (atau hari masuk berikutnya). Null = jadwal belum diatur.
  final AturanModel? aturan;

  /// Null = server belum mengirim status presensi.
  final AksesPresensiModel? presensi;

  factory RingkasanDashboardModel.fromJson(Map<String, dynamic> json) {
    final aturan = json['aturan'];
    final presensi = json['presensi'];

    return RingkasanDashboardModel(
      rekap: RekapPresensiModel.fromJson(json['rekap'] as Map<String, dynamic>),
      aturan: aturan is Map<String, dynamic> ? AturanModel.fromJson(aturan) : null,
      presensi: presensi is Map<String, dynamic>
          ? AksesPresensiModel.fromJson(presensi)
          : null,
    );
  }
}
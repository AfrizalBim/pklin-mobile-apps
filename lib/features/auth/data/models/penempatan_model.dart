import 'aturan_model.dart';

/// Penempatan PKL aktif siswa beserta aturan jam kerja mitranya.
class PenempatanModel {
  const PenempatanModel({required this.id, this.aturan = const []});

  final int id;
  final List<AturanModel> aturan;

  // TODO: tambahkan nama mitra, koordinat, dan guru pembimbing
  // saat dibutuhkan halaman lain.

  factory PenempatanModel.fromJson(Map<String, dynamic> json) {
    final mitra = json['mitra'];
    final aturan = mitra is Map<String, dynamic> ? mitra['aturan'] : null;

    return PenempatanModel(
      id: (json['id'] as num).toInt(),
      aturan: aturan is List
          ? aturan
              .whereType<Map<String, dynamic>>()
              .map(AturanModel.fromJson)
              .toList()
          : const [],
    );
  }

  /// Aturan hari ini bila ada hari masuknya. Jika hari ini libur atau tidak
  /// punya aturan (mis. akhir pekan), dipakai hari kerja pertama dalam seminggu.
  AturanModel? aturanAktif(DateTime sekarang) {
    final kerja = aturan.where((a) => a.isMasuk && a.jamMasuk != null).toList()
      ..sort((a, b) => (a.hari ?? 8).compareTo(b.hari ?? 8));

    for (final a in kerja) {
      if (a.hari == sekarang.weekday) return a;
    }
    return kerja.isEmpty ? null : kerja.first;
  }
}
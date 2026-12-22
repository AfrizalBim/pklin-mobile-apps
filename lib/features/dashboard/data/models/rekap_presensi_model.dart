/// Rekap presensi selama masa PKL, dihitung oleh backend.
class RekapPresensiModel {
  const RekapPresensiModel({
    required this.hadir,
    required this.izin,
    required this.terlambat,
    required this.alpha,
    required this.libur,
  });

  /// Sudah termasuk yang terlambat.
  final int hadir;

  /// Izin dan sakit.
  final int izin;
  final int terlambat;
  final int alpha;
  final int libur;

  factory RekapPresensiModel.fromJson(Map<String, dynamic> json) {
    int angka(String key) => (json[key] as num?)?.toInt() ?? 0;

    return RekapPresensiModel(
      hadir: angka('hadir'),
      izin: angka('izin'),
      terlambat: angka('terlambat'),
      alpha: angka('alpha'),
      libur: angka('libur'),
    );
  }
}
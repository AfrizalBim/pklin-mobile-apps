/// Aturan jam kerja satu hari dari dashboard admin (1 = Senin ... 7 = Minggu).
class AturanModel {
  const AturanModel({
    required this.status,
    this.hari,
    this.jamMasuk,
    this.jamPulang,
    this.batasMenit,
    this.radiusGps,
  });

  final int? hari;

  /// 'masuk' atau 'libur'.
  final String status;

  /// Format 'HH:mm'.
  final String? jamMasuk;
  final String? jamPulang;

  /// Toleransi keterlambatan dalam menit.
  final int? batasMenit;
  final int? radiusGps;

  bool get isMasuk => status == 'masuk';

  factory AturanModel.fromJson(Map<String, dynamic> json) {
    return AturanModel(
      hari: (json['hari'] as num?)?.toInt(),
      status: json['status'] as String? ?? 'masuk',
      jamMasuk: _hhmm(json['jam_masuk']),
      jamPulang: _hhmm(json['jam_pulang']),
      batasMenit: (json['batas_menit'] as num?)?.toInt(),
      radiusGps: (json['radius_gps'] as num?)?.toInt(),
    );
  }

  /// '07:30:00' → '07:30'.
  static String? _hhmm(Object? value) {
    if (value is! String || value.length < 5) return null;
    return value.substring(0, 5);
  }
}
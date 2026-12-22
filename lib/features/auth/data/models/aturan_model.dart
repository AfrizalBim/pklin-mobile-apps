/// Jam kerja satu hari, dikirim server lewat `GET /dashboard`.
class AturanModel {
  const AturanModel({this.jamMasuk, this.jamPulang, this.batasMenit});

  /// Format "HH:mm".
  final String? jamMasuk;
  final String? jamPulang;
  final int? batasMenit;

  factory AturanModel.fromJson(Map<String, dynamic> json) {
    return AturanModel(
      jamMasuk: _hhmm(json['jam_masuk']),
      jamPulang: _hhmm(json['jam_pulang']),
      batasMenit: (json['batas_menit'] as num?)?.toInt(),
    );
  }

  /// Kolom TIME MySQL berbentuk "07:30:00" → "07:30".
  static String? _hhmm(Object? value) {
    if (value is! String || value.length < 5) return null;
    return value.substring(0, 5);
  }
}

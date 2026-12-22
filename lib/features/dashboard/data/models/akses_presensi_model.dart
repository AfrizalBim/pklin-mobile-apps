/// Apakah presensi sedang dibuka, ditentukan server.
class AksesPresensiModel {
  const AksesPresensiModel({
    required this.buka,
    required this.pesan,
    this.jenis,
  });

  final bool buka;

  /// 'masuk' atau 'pulang'; null jika ditutup.
  final String? jenis;
  final String pesan;

  /// Surat izin/sakit hanya bisa dikirim saat presensi masuk dibuka.
  bool get bolehIzin => jenis == 'masuk';

  factory AksesPresensiModel.fromJson(Map<String, dynamic> json) {
    return AksesPresensiModel(
      buka: json['buka'] as bool,
      jenis: json['jenis'] as String?,
      pesan: json['pesan'] as String,
    );
  }
}

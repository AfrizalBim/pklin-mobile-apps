import '../../../auth/data/models/aturan_model.dart';

/// Keterangan jam kerja yang tampil di kartu profil dashboard.
class JamKerjaModel {
  const JamKerjaModel({
    this.waktuMasuk,
    this.toleransiMenit,
    this.waktuPulang,
  });

  factory JamKerjaModel.fromAturan(AturanModel aturan) {
    return JamKerjaModel(
      waktuMasuk: aturan.jamMasuk,
      toleransiMenit: aturan.batasMenit,
      waktuPulang: aturan.jamPulang,
    );
  }

  /// Format 'HH:mm'.
  final String? waktuMasuk;
  final int? toleransiMenit;
  final String? waktuPulang;
}
class SiswaProfileModel {
  const SiswaProfileModel({
    required this.id,
    required this.nis,
    required this.nama,
    required this.kelas,
    this.fotoUrl,
  });

  final int id;
  final String nis;
  final String nama;
  final String kelas;
  final String? fotoUrl;

  factory SiswaProfileModel.fromJson(Map<String, dynamic> json) {
    return SiswaProfileModel(
      id: (json['id'] as num).toInt(),
      nis: json['nis'] as String,
      nama: json['nama'] as String,
      kelas: json['kelas'] as String,
      fotoUrl: json['foto_url'] as String?,
    );
  }

  SiswaProfileModel copyWith({String? fotoUrl}) {
    return SiswaProfileModel(
      id: id,
      nis: nis,
      nama: nama,
      kelas: kelas,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }
    /// Salinan dengan foto baru; [url] null = foto dihapus.
  SiswaProfileModel withFoto(String? url) {
    return SiswaProfileModel(
      id: id,
      nis: nis,
      nama: nama,
      kelas: kelas,
      fotoUrl: url,
    );
  }
}
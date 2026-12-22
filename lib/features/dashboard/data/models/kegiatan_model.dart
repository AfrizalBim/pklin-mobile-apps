import '../../../../core/utils/date_helper.dart';

class KegiatanModel {
  const KegiatanModel({
    this.id,
    required this.nama,
    required this.tanggal,
    required this.jam,
  });

  factory KegiatanModel.fromJson(Map<String, dynamic> json) {
    return KegiatanModel(
      id: (json['id'] as num).toInt(),
      nama: json['isi'] as String,
      tanggal: DateHelper.tanggal(DateTime.parse(json['tanggal'] as String)),
      jam: json['jam'] as String? ?? '-',
    );
  }

  /// Null = belum disimpan di server (hasil form).
  final int? id;
  final String nama;
  final String tanggal;
  final String jam;
}
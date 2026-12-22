import '../../../../shared/enums/status_presensi.dart';

class PresensiModel {
  const PresensiModel({
    required this.tanggal,
    required this.jam,
    required this.status,
    this.fotoUrl,
  });

  factory PresensiModel.fromJson(Map<String, dynamic> json) {
    final jam = json['jam'] as String?;
    return PresensiModel(
      tanggal: DateTime.parse(json['tanggal'] as String),
      jam: jam == null ? '-' : '$jam WIB',
      status: StatusPresensi.values.byName(json['status'] as String),
      fotoUrl: json['foto_url'] as String?,
    );
  }

  final DateTime tanggal;
  final String jam;
  final StatusPresensi status;
  final String? fotoUrl;
}
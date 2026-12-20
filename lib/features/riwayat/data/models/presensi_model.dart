import '../../../../shared/enums/status_presensi.dart';

class PresensiModel {
  const PresensiModel({
    required this.tanggal,
    required this.jam,
    required this.status,
    this.fotoPath,
  });

  /// Tanggal presensi (dipakai untuk filter per bulan)
  final DateTime tanggal;
  final String jam;
  final StatusPresensi status;

  /// Foto bukti presensi (nanti dari API). Null = tampil ikon placeholder.
  final String? fotoPath;
}
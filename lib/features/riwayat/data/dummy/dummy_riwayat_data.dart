import '../../../../shared/enums/status_presensi.dart';
import '../models/presensi_model.dart';

final dummyRiwayat = <PresensiModel>[
  // Desember 2026
  PresensiModel(
    tanggal: DateTime(2026, 12, 19),
    jam: '07:55 WIB',
    status: StatusPresensi.hadir,
  ),
  PresensiModel(
    tanggal: DateTime(2026, 12, 18),
    jam: '07:48 WIB',
    status: StatusPresensi.hadir,
  ),
  PresensiModel(
    tanggal: DateTime(2026, 12, 17),
    jam: '08:20 WIB',
    status: StatusPresensi.izin,
  ),
  PresensiModel(
    tanggal: DateTime(2026, 12, 16),
    jam: '07:59 WIB',
    status: StatusPresensi.hadir,
  ),
  // November 2026
  PresensiModel(
    tanggal: DateTime(2026, 11, 28),
    jam: '07:50 WIB',
    status: StatusPresensi.hadir,
  ),
  PresensiModel(
    tanggal: DateTime(2026, 11, 27),
    jam: '08:05 WIB',
    status: StatusPresensi.sakit,
  ),
  PresensiModel(
    tanggal: DateTime(2026, 11, 26),
    jam: '07:45 WIB',
    status: StatusPresensi.hadir,
  ),
];
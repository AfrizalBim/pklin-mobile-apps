import '../../../../shared/enums/status_presensi.dart';
import '../models/presensi_model.dart';

const dummyBulanIni = 'Desember 2026';

const dummyRiwayat = <PresensiModel>[
  PresensiModel(
    tanggal: '19 Desember 2026',
    jam: '07:55 WIB',
    status: StatusPresensi.hadir,
  ),
  PresensiModel(
    tanggal: '18 Desember 2026',
    jam: '07:48 WIB',
    status: StatusPresensi.hadir,
  ),
  PresensiModel(
    tanggal: '17 Desember 2026',
    jam: '08:20 WIB',
    status: StatusPresensi.izin,
  ),
  PresensiModel(
    tanggal: '16 Desember 2026',
    jam: '07:59 WIB',
    status: StatusPresensi.hadir,
  ),
];
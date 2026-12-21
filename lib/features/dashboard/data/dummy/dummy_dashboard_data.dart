import '../models/kegiatan_model.dart';
import '../models/student_model.dart';
import '../models/jam_kerja_model.dart';

const dummyStudent = StudentModel(
  name: 'Nama Siswa',
  kelas: 'XI',
  studentId: '23139023',
  jurusan: 'Teknik Komputer Jaringan',
  hadir: 20,
  izin: 1,
  terlambat: 0,
  alpha: 0,
  libur: 0,
  jamKerja: JamKerjaModel(
    waktuMasuk: '07:30',
    toleransiMenit: 15,
    waktuPulang: '16:00',
  ),
);

const dummyKegiatan = <KegiatanModel>[
  KegiatanModel(
    nama: 'Instalasi kabel LAN',
    tanggal: '18 Des 2026',
    jam: '08:15',
  ),
  KegiatanModel(
    nama: 'Konfigurasi router',
    tanggal: '17 Des 2026',
    jam: '09:30',
  ),
  KegiatanModel(
    nama: 'Maintenance komputer',
    tanggal: '16 Des 2026',
    jam: '10:00',
  ),
];

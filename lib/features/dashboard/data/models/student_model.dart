import '../../../auth/data/models/auth_user_model.dart';
import 'jam_kerja_model.dart';

class StudentModel {
  const StudentModel({
    required this.name,
    required this.kelas,
    required this.studentId,
    required this.hadir,
    required this.izin,
    required this.terlambat,
    required this.alpha,
    required this.libur,
    this.jurusan,
    this.fotoUrl,
    this.jamKerja,
  });

  /// Identitas dan jam kerja dari data login. Statistik masih 0
  /// sampai endpoint rekap presensi tersedia.
  factory StudentModel.fromAuthUser(AuthUser user) {
    final siswa = user.siswa;
    final aturan = user.penempatan?.aturanAktif(DateTime.now());

    return StudentModel(
      name: siswa?.nama ?? user.name,
      kelas: siswa?.kelas ?? '-',
      studentId: siswa?.nis ?? '-',
      fotoUrl: siswa?.fotoUrl,
      // TODO: ambil hadir/izin/terlambat/alpha/libur dari API rekap presensi.
      hadir: 0,
      izin: 0,
      terlambat: 0,
      alpha: 0,
      libur: 0,
      jamKerja: aturan == null ? null : JamKerjaModel.fromAturan(aturan),
    );
  }

  final String name;
  final String kelas;
  final String studentId;
  final int hadir;
  final int izin;
  final int terlambat;
  final int alpha;
  final int libur;

  /// Null = tidak ditampilkan (belum ada kolom jurusan di backend).
  final String? jurusan;

  /// Null = tampil ikon placeholder.
  final String? fotoUrl;

  /// Null = baris keterangan menampilkan "-".
  final JamKerjaModel? jamKerja;
}
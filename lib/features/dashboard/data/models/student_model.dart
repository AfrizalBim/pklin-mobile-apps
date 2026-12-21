import '../../../auth/data/models/auth_user_model.dart';

class StudentModel {
  const StudentModel({
    required this.name,
    required this.kelas,
    required this.studentId,
    required this.hadir,
    required this.izin,
    required this.libur,
    this.jurusan,
    this.fotoUrl,
  });

  /// Data identitas dari login. Statistik masih 0 sampai endpoint tersedia.
  factory StudentModel.fromAuthUser(AuthUser user) {
    final siswa = user.siswa;
    return StudentModel(
      name: siswa?.nama ?? user.name,
      kelas: siswa?.kelas ?? '-',
      studentId: siswa?.nis ?? '-',
      fotoUrl: siswa?.fotoUrl,
      // TODO: ambil hadir/izin/libur dari API rekap presensi.
      hadir: 0,
      izin: 0,
      libur: 0,
    );
  }

  final String name;
  final String kelas;
  final String studentId;
  final int hadir;
  final int izin;
  final int libur;

  /// Null = tidak ditampilkan (belum ada kolom jurusan di backend).
  final String? jurusan;

  /// Null = tampil ikon placeholder.
  final String? fotoUrl;
}
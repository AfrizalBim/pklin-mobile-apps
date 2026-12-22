import '../../../auth/data/models/auth_user_model.dart';
import 'jam_kerja_model.dart';
import 'ringkasan_dashboard_model.dart';

class StudentModel {
  const StudentModel({
    required this.name,
    required this.kelas,
    required this.studentId,
    this.hadir,
    this.izin,
    this.terlambat,
    this.alpha,
    this.libur,
    this.jurusan,
    this.fotoUrl,
    this.jamKerja,
  });

  /// Identitas dari data login. Statistik dan jam kerja masih kosong (null)
  /// sampai ringkasan dari server dimuat; lihat [withRingkasan].
  factory StudentModel.fromAuthUser(AuthUser user) {
    final siswa = user.siswa;

    return StudentModel(
      name: siswa?.nama ?? user.name,
      kelas: siswa?.kelas ?? '-',
      studentId: siswa?.nis ?? '-',
      fotoUrl: siswa?.fotoUrl,
    );
  }

  final String name;
  final String kelas;
  final String studentId;

  /// Null = belum dimuat (tampil "-").
  final int? hadir;
  final int? izin;
  final int? terlambat;
  final int? alpha;
  final int? libur;

  /// Null = tidak ditampilkan (belum ada kolom jurusan di backend).
  final String? jurusan;

  /// Null = tampil ikon placeholder.
  final String? fotoUrl;

  /// Null = baris keterangan menampilkan "-".
  final JamKerjaModel? jamKerja;

  StudentModel withRingkasan(RingkasanDashboardModel ringkasan) {
    final aturan = ringkasan.aturan;

    return StudentModel(
      name: name,
      kelas: kelas,
      studentId: studentId,
      jurusan: jurusan,
      fotoUrl: fotoUrl,
      hadir: ringkasan.rekap.hadir,
      izin: ringkasan.rekap.izin,
      terlambat: ringkasan.rekap.terlambat,
      alpha: ringkasan.rekap.alpha,
      libur: ringkasan.rekap.libur,
      jamKerja: aturan == null ? null : JamKerjaModel.fromAturan(aturan),
    );
  }
}
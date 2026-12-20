class StudentModel {
  const StudentModel({
    required this.name,
    required this.kelas,
    required this.studentId,
    required this.jurusan,
    required this.hadir,
    required this.izin,
    required this.libur,
  });

  final String name;
  final String kelas;
  final String studentId;
  final String jurusan;
  final int hadir;
  final int izin;
  final int libur;
}
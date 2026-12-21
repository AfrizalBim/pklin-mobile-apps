import 'siswa_profile_model.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.status,
    this.email,
    this.siswa,
  });

  final int id;
  final String name;
  final String username;
  final String status;
  final String? email;
  final SiswaProfileModel? siswa;

  // TODO: tambahkan `penempatan` (mitra, aturan jam, radius GPS, guru)
  // saat dibutuhkan halaman presensi.

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final siswa = json['siswa'];
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      username: json['username'] as String,
      status: json['status'] as String,
      email: json['email'] as String?,
      siswa: siswa is Map<String, dynamic>
          ? SiswaProfileModel.fromJson(siswa)
          : null,
    );
  }
}
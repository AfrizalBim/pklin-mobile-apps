import 'penempatan_model.dart';
import 'siswa_profile_model.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.status,
    this.email,
    this.siswa,
    this.penempatan,
  });

  final int id;
  final String name;
  final String username;
  final String status;
  final String? email;
  final SiswaProfileModel? siswa;

  /// Null jika siswa belum punya penempatan aktif.
  final PenempatanModel? penempatan;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final siswa = json['siswa'];
    final penempatan = json['penempatan'];

    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      username: json['username'] as String,
      status: json['status'] as String,
      email: json['email'] as String?,
      siswa: siswa is Map<String, dynamic>
          ? SiswaProfileModel.fromJson(siswa)
          : null,
      penempatan: penempatan is Map<String, dynamic>
          ? PenempatanModel.fromJson(penempatan)
          : null,
    );
  }

  AuthUser copyWith({SiswaProfileModel? siswa}) {
    return AuthUser(
      id: id,
      name: name,
      username: username,
      status: status,
      email: email,
      siswa: siswa ?? this.siswa,
      penempatan: penempatan,
    );
  }
}
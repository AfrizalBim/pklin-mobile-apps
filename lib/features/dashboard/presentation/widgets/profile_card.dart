import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/student_model.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.student,
    this.onChangeFoto,
    this.isUploadingFoto = false,
  });

  final StudentModel student;

  /// Dipanggil saat foto/badge ditekan. Null = foto tidak bisa diganti.
  final VoidCallback? onChangeFoto;

  /// True = tampilkan loading di atas foto.
  final bool isUploadingFoto;
  String _two(int? v) => v == null ? '-' : v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final jurusan = student.jurusan;
    final jamKerja = student.jamKerja;
    final toleransi = jamKerja?.toleransiMenit;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _Avatar(
            fotoUrl: student.fotoUrl,
            onTap: onChangeFoto,
            isLoading: isUploadingFoto,
          ),
          const SizedBox(height: 14),
          Text(
            student.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.chip,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  student.kelas,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFCBD5E1),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'ID: ${student.studentId}',
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
            ],
          ),
          if (jurusan != null && jurusan.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              jurusan,
              style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                _Stat(value: _two(student.hadir), label: 'HADIR'),
                const _VerticalLine(),
                _Stat(value: _two(student.izin), label: 'IZIN'),
                const _VerticalLine(),
                _Stat(
                  value: _two(student.terlambat),
                  label: 'TERLAMBAT',
                  flex: 3,
                ),
                const _VerticalLine(),
                _Stat(value: _two(student.alpha), label: 'ALPHA'),
                const _VerticalLine(),
                _Stat(value: _two(student.libur), label: 'LIBUR'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 6,
              children: [
                _InfoItem(
                  label: 'Waktu Masuk',
                  value: jamKerja?.waktuMasuk ?? '-',
                ),
                _InfoItem(
                  label: 'Toleransi Terlambat',
                  value: toleransi == null ? '-' : '$toleransi mnt',
                ),
                _InfoItem(
                  label: 'Waktu Pulang',
                  value: jamKerja?.waktuPulang ?? '-',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({this.fotoUrl, this.onTap, this.isLoading = false});

  final String? fotoUrl;
  final VoidCallback? onTap;
  final bool isLoading;

  /// Foto awal sebelum siswa mengunggah sendiri.
  Widget _placeholder() => Container(
        color: const Color(0xFFDDE5F5),
        child: const Icon(
          Icons.person_rounded,
          size: 56,
          color: Color(0xFF94A3B8),
        ),
      );

  Widget _foto() {
    final url = fotoUrl;
    if (url == null || url.isEmpty) return _placeholder();
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ganti foto profil',
      child: GestureDetector(
        onTap: isLoading ? null : onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _foto(),
                    if (isLoading)
                      Container(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: const Center(
                          child: SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: -4,
              bottom: -4,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.badge,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.flex = 2});

  final String value;
  final String label;

  /// Lebar relatif kolom; "TERLAMBAT" butuh ruang lebih.
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppColors.statNumber,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalLine extends StatelessWidget {
  const _VerticalLine();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, color: AppColors.divider);
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.access_time_rounded,
          size: 12,
          color: AppColors.textGrey,
        ),
        const SizedBox(width: 4),
        Text(
          '$label: $value',
          style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
        ),
      ],
    );
  }
}

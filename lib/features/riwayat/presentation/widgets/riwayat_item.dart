import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../data/models/presensi_model.dart';
import '../../../../core/utils/date_helper.dart';

class RiwayatItem extends StatelessWidget {
  const RiwayatItem({super.key, required this.data});

  final PresensiModel data;

  Color get _statusColor {
    switch (data.status) {
      case StatusPresensi.hadir:
        return AppColors.hadir; // abu kebiruan seperti desain
      case StatusPresensi.izin:
        return AppColors.izin;
      case StatusPresensi.sakit:
        return AppColors.sakit;
      case StatusPresensi.alpha:
        return AppColors.alpha;
    }
  }

  Widget _placeholder() => Container(
    color: const Color(0xFFF0F1F3),
    child: const Icon(
      Icons.image_rounded,
      size: 28,
      color: AppColors.cameraButton,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Foto bukti presensi (placeholder dulu)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 56,
              height: 56,
              child: data.fotoUrl == null
                  ? _placeholder()
                  : Image.network(
                      data.fotoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(),
                    ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateHelper.tanggalPanjang(data.tanggal),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: AppColors.icon,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data.jam,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.icon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: _statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              data.status.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

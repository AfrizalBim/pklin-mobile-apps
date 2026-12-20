import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';

class PresensiLocationCard extends StatelessWidget {
  const PresensiLocationCard({super.key, this.coordinateLabel});

  /// Teks koordinat hasil GPS, mis. "-6.17540°, 106.82720°".
  /// Null = lokasi belum tersedia.
  final String? coordinateLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 20, color: AppColors.cameraButton),
                const SizedBox(width: 8),
                const Text(
                  'Lokasi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                // Penanda bahwa lokasi diambil otomatis dan tidak bisa diubah.
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chip,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 12, color: AppColors.icon),
                      SizedBox(width: 4),
                      Text(
                        'Otomatis',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.icon,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Peta (placeholder, nanti diganti flutter_map / Google Maps)
          SizedBox(
            height: 160,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: const Color(0xFFE5E7EB),
                    child: const Center(
                      child: Icon(
                        Icons.map_outlined,
                        size: 44,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      coordinateLabel ?? 'Lokasi tidak tersedia',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
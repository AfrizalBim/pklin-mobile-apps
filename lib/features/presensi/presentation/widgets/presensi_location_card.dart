import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/lokasi_presensi_model.dart';
import 'lokasi_map_view.dart';

class PresensiLocationCard extends StatelessWidget {
  const PresensiLocationCard({super.key, this.lokasi, this.aktif = true});

  /// Lokasi hasil GPS (otomatis, tidak bisa diubah).
  /// Null = lokasi belum tersedia, tampil placeholder abu-abu.
  final LokasiPresensi? lokasi;

  /// false = kartu nonaktif (presensi izin/sakit tidak memakai lokasi).
  final bool aktif;

  @override
  Widget build(BuildContext context) {
    final data = aktif ? lokasi : null;

    return Opacity(
      opacity: aktif ? 1 : 0.6,
      child: Container(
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
                  Icon(
                    aktif
                        ? Icons.location_on_outlined
                        : Icons.location_off_outlined,
                    size: 20,
                    color: AppColors.cameraButton,
                  ),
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
                  _Badge(aktif: aktif),
                ],
              ),
            ),
            SizedBox(
              height: 200,
              width: double.infinity,
              child: !aktif
                  ? const _LokasiNonaktif()
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: data != null
                              ? LokasiMapView(lokasi: data)
                              : Container(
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
                              data?.koordinatLabel ?? 'Lokasi tidak tersedia',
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
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.aktif});

  final bool aktif;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            aktif ? Icons.lock_outline_rounded : Icons.block_rounded,
            size: 12,
            color: AppColors.icon,
          ),
          const SizedBox(width: 4),
          Text(
            aktif ? 'Otomatis' : 'Nonaktif',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.icon,
            ),
          ),
        ],
      ),
    );
  }
}

class _LokasiNonaktif extends StatelessWidget {
  const _LokasiNonaktif();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE5E7EB),
      padding: const EdgeInsets.all(24),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 44,
              color: Color(0xFF9CA3AF),
            ),
            SizedBox(height: 8),
            Text(
              'Lokasi tidak diperlukan untuk izin atau sakit.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
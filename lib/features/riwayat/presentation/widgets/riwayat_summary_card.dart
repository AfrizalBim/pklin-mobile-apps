import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';

class RiwayatSummaryCard extends StatelessWidget {
  const RiwayatSummaryCard({
    super.key,
    required this.totalHadir,
    required this.bulan,
  });

  final int totalHadir;
  final String bulan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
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
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Hadir',
                    style: TextStyle(fontSize: 12, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalHadir Hari',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.statNumber,
                    ),
                  ),
                ],
              ),
            ),
            Container(width: 1, color: AppColors.divider),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Bulan Ini',
                    style: TextStyle(fontSize: 12, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bulan,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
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
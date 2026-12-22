import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';

class RiwayatSummaryCard extends StatelessWidget {
  const RiwayatSummaryCard({
    super.key,
    required this.totalHadir,
    required this.bulan,
    required this.isBulanIni,
    required this.onBulanTap,
  });

  final int? totalHadir;

  /// Contoh: "Desember 2026"
  final String bulan;

  /// true = label "Bulan Ini", false = label "Bulan"
  final bool isBulanIni;
  final VoidCallback onBulanTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Hadir',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${totalHadir ?? '-'} Hari',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statNumber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(width: 1, color: AppColors.divider),
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: onBulanTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isBulanIni ? 'Bulan Ini' : 'Bulan',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  bulan,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
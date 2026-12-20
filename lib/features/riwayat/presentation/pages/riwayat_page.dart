import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../data/dummy/dummy_riwayat_data.dart';
import '../widgets/riwayat_item.dart';
import '../widgets/riwayat_summary_card.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final totalHadir =
        dummyRiwayat.where((e) => e.status == StatusPresensi.hadir).length;

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true),
      endDrawer: const AppEndDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          RiwayatSummaryCard(totalHadir: totalHadir, bulan: dummyBulanIni),
          const SizedBox(height: 20),
          if (dummyRiwayat.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 80),
              child: Center(
                child: Text(
                  'Belum ada riwayat presensi',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ),
            )
          else
            for (final item in dummyRiwayat) ...[
              RiwayatItem(data: item),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
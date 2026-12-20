import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../riwayat/presentation/pages/riwayat_page.dart';
import '../../data/dummy/dummy_dashboard_data.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/kegiatan_section.dart';
import '../widgets/profile_card.dart';
import '../../../presensi/presentation/pages/presensi_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(),
      endDrawer: const AppEndDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          children: [
            const ProfileCard(student: dummyStudent),
            const SizedBox(height: 28),
            KegiatanSection(
              items: dummyKegiatan,
              onCatat: () => _showInfo(context, 'Fitur catat kegiatan menyusul'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DashboardBottomBar(
        onRiwayat: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RiwayatPage()),
        ),
                onCamera: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PresensiPage()),
        ),
        onBantuan: () => _showInfo(context, 'Halaman bantuan menyusul'),
      ),
    );
  }
}
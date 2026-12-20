import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/dummy/dummy_dashboard_data.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/kegiatan_section.dart';
import '../widgets/profile_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: AppBar(
        backgroundColor: AppColors.dashboardBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu_rounded, size: 30),
              color: AppColors.textDark,
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider),
        ),
      ),
      endDrawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              const ListTile(
                title: Text(
                  'Menu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Keluar'),
                onTap: () => _logout(context),
              ),
            ],
          ),
        ),
      ),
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
        onRiwayat: () => _showInfo(context, 'Halaman riwayat menyusul'),
        onCamera: () => _showInfo(context, 'Presensi kamera menyusul'),
        onBantuan: () => _showInfo(context, 'Halaman bantuan menyusul'),
      ),
    );
  }
}
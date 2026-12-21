import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../presensi/presentation/pages/presensi_kamera_page.dart';
import '../../../riwayat/presentation/pages/riwayat_page.dart';
import '../../data/dummy/dummy_dashboard_data.dart';
import '../../data/models/kegiatan_model.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/kegiatan_detail_dialog.dart';
import '../widgets/kegiatan_form_dialog.dart';
import '../widgets/kegiatan_section.dart';
import '../widgets/profile_card.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../data/models/student_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Salinan yang bisa diubah dari data dummy.
  // TODO: ganti dengan data dari API / penyimpanan lokal.
  final List<KegiatanModel> _kegiatan = List.of(dummyKegiatan);

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _tambahKegiatan() async {
    final result = await showKegiatanFormDialog(context);
    if (result == null || !mounted) return;

    setState(() => _kegiatan.insert(0, result)); // terbaru di atas
    _showInfo('Kegiatan berhasil dicatat');
  }

  Future<void> _lihatDetail(int index) async {
    final item = _kegiatan[index];
    final action = await showKegiatanDetailDialog(context, item);
    if (action == null || !mounted) return;

    switch (action) {
      case KegiatanAction.edit:
        final updated = await showKegiatanFormDialog(context, initial: item);
        if (updated == null || !mounted) return;
        setState(() => _kegiatan[index] = updated);
        _showInfo('Kegiatan berhasil diperbarui');
      case KegiatanAction.hapus:
        final confirmed = await showHapusKegiatanConfirm(context, item);
        if (confirmed != true || !mounted) return;
        setState(() => _kegiatan.removeAt(index));
        _showInfo('Kegiatan dihapus');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthSession.instance.user;
    final student = user == null ? dummyStudent : StudentModel.fromAuthUser(user);
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(),
      endDrawer: const AppEndDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          children: [
            ProfileCard(student: student),
            const SizedBox(height: 28),
            KegiatanSection(
              items: _kegiatan,
              onCatat: _tambahKegiatan,
              onItemTap: _lihatDetail,
            ),
          ],
        ),
      ),
      bottomNavigationBar: DashboardBottomBar(
        onRiwayat: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RiwayatPage()),
        ),
        onCamera: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PresensiKameraPage()),
        ),
        onBantuan: () => _showInfo('Halaman bantuan menyusul'),
      ),
    );
  }
}
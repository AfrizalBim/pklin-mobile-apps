import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_route_observer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../../auth/data/services/profile_service.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../../presensi/presentation/pages/presensi_kamera_page.dart';
import '../../../riwayat/presentation/pages/riwayat_page.dart';
import '../../data/dummy/dummy_dashboard_data.dart';
import '../../data/models/kegiatan_model.dart';
import '../../data/models/ringkasan_dashboard_model.dart';
import '../../data/models/student_model.dart';
import '../../data/services/dashboard_service.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/kegiatan_detail_dialog.dart';
import '../widgets/kegiatan_form_dialog.dart';
import '../widgets/kegiatan_section.dart';
import '../widgets/profile_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with RouteAware {
  // Salinan yang bisa diubah dari data dummy.
  // TODO: ganti dengan data dari API / penyimpanan lokal.
  final List<KegiatanModel> _kegiatan = List.of(dummyKegiatan);

  final _profileService = ProfileService();
  final _dashboardService = DashboardService();

  RingkasanDashboardModel? _ringkasan;
  bool _memuatRingkasan = false;
  bool _uploadingFoto = false;

  /// Identitas dari sesi login + rekap/jam kerja dari server (jika sudah dimuat).
  StudentModel get _student {
    final user = AuthSession.instance.user;
    final dasar =
        user == null ? dummyStudent : StudentModel.fromAuthUser(user);
    final ringkasan = _ringkasan;
    return ringkasan == null ? dasar : dasar.withRingkasan(ringkasan);
  }

  @override
  void initState() {
    super.initState();
    _muatRingkasan();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  /// Kembali dari halaman lain (Presensi, Riwayat): segarkan angka rekap.
  @override
  void didPopNext() => _muatRingkasan();

  Future<void> _muatRingkasan() async {
    if (_memuatRingkasan) return;
    _memuatRingkasan = true;

    try {
      final hasil = await _dashboardService.ambilRingkasan();
      if (!mounted) return;
      setState(() => _ringkasan = hasil);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        await _keLogin(); // token dicabut / kedaluwarsa
        return;
      }
      _showInfo(e.message);
    } finally {
      _memuatRingkasan = false;
    }
  }

  Future<void> _keLogin() async {
    await AuthSession.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _gantiFoto() async {
    if (_uploadingFoto) return;

    String? path;
    try {
      path = await _profileService.pilihFoto();
    } on ApiException catch (e) {
      if (mounted) _showInfo(e.message);
      return;
    }
    if (path == null || !mounted) return;

    setState(() => _uploadingFoto = true);
    try {
      await _profileService.uploadFoto(path); // sesi sudah diperbarui di service
      if (!mounted) return;
      setState(() => _uploadingFoto = false);
      _showInfo('Foto profil diperbarui');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _uploadingFoto = false);
      _showInfo(e.message);
    } finally {
      await _profileService.bersihkanSementara();
    }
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
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(),
      endDrawer: const AppEndDrawer(),
      body: RefreshIndicator(
        onRefresh: _muatRingkasan,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              ProfileCard(
                student: _student,
                isUploadingFoto: _uploadingFoto,
                onChangeFoto: _gantiFoto,
              ),
              const SizedBox(height: 28),
              KegiatanSection(
                items: _kegiatan,
                onCatat: _tambahKegiatan,
                onItemTap: _lihatDetail,
              ),
            ],
          ),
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
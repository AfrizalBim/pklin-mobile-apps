import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_route_observer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../../auth/data/services/profile_service.dart';
import '../../../presensi/presentation/pages/presensi_kamera_page.dart';
import '../../../riwayat/presentation/pages/riwayat_page.dart';
import '../../data/models/kegiatan_model.dart';
import '../../data/models/ringkasan_dashboard_model.dart';
import '../../data/models/student_model.dart';
import '../../data/services/dashboard_service.dart';
import '../../data/services/kegiatan_service.dart';
import '../widgets/dashboard_bottom_bar.dart';
import '../widgets/kegiatan_actions.dart';
import '../widgets/kegiatan_section.dart';
import '../widgets/profile_card.dart';
import '../widgets/foto_profil_sheet.dart';
import 'kegiatan_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with RouteAware {
  static const _batasKegiatan = 5;

  final _profileService = ProfileService();
  final _dashboardService = DashboardService();
  final _kegiatanService = KegiatanService();

  List<KegiatanModel>? _kegiatan; // null = belum dimuat
  int _permintaanKegiatan = 0;
  RingkasanDashboardModel? _ringkasan;
  Future<bool>? _prosesRingkasan;
  Timer? _timerAkses;
  bool _membukaKamera = false;
  bool _uploadingFoto = false;

  StudentModel get _student {
    final dasar = StudentModel.fromAuthUser(AuthSession.instance.user);
    final ringkasan = _ringkasan;
    return ringkasan == null ? dasar : dasar.withRingkasan(ringkasan);
  }

  @override
  void initState() {
    super.initState();
    _muatSemua();
    // Status presensi berubah mengikuti jam, jadi disegarkan berkala.
    _timerAkses = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _muatRingkasan(diam: true),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) appRouteObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _timerAkses?.cancel();
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => _muatSemua();

  Future<void> _muatSemua() async {
    await Future.wait([_muatRingkasan(), _muatKegiatan()]);
  }

  /// True jika berhasil. Pemanggil yang bersamaan memakai satu permintaan.
  Future<bool> _muatRingkasan({bool diam = false}) {
    return _prosesRingkasan ??= _ambilRingkasan(diam)
        .whenComplete(() => _prosesRingkasan = null);
  }

  Future<bool> _ambilRingkasan(bool diam) async {
    try {
      final hasil = await _dashboardService.ambilRingkasan();
      if (!mounted) return false;
      setState(() => _ringkasan = hasil);
      return true;
    } on ApiException catch (e) {
      if (!diam) await _tanganiError(e);
      return false;
    }
  }

  /// Cek ulang ke server sebelum membuka kamera.
  Future<void> _bukaKamera() async {
    if (_membukaKamera) return;
    _membukaKamera = true;
    try {
      final berhasil = await _muatRingkasan();
      if (!mounted || !berhasil) return;

      final akses = _ringkasan?.presensi;
      if (akses != null && !akses.buka) {
        _showInfo(akses.pesan);
        return;
      }

      // Tidak di-await agar tombol tidak terkunci selama halaman terbuka.
      unawaited(Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              PresensiKameraPage(bolehIzin: akses?.bolehIzin ?? true),
        ),
      ));
    } finally {
      _membukaKamera = false;
    }
  }

  Future<void> _muatKegiatan() async {
    final id = ++_permintaanKegiatan;
    try {
      final hasil = await _kegiatanService.ambil(limit: _batasKegiatan);
      if (!mounted || id != _permintaanKegiatan) return;
      setState(() => _kegiatan = hasil);
    } on ApiException catch (e) {
      await _tanganiError(e);
    }
  }

  Future<void> _tanganiError(ApiException e) async {
    if (!mounted) return;
    if (e.isUnauthorized) {
      await keHalamanLogin(context);
      return;
    }
    _showInfo(e.message);
  }

  void _showInfo(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

    /// Foto ditekan: tampilkan preview + pilihan Ganti / Hapus.
  Future<void> _bukaMenuFoto() async {
    if (_uploadingFoto) return;

    final aksi = await showFotoProfilSheet(context, fotoUrl: _student.fotoUrl);
    if (aksi == null || !mounted) return;

    switch (aksi) {
      case FotoProfilAksi.ganti:
        await _gantiFoto();
      case FotoProfilAksi.hapus:
        if (await konfirmasiHapusFoto(context)) await _hapusFoto();
    }
  }

  Future<void> _hapusFoto() async {
    if (!mounted) return;
    setState(() => _uploadingFoto = true);

    try {
      await _profileService.hapusFoto(); // sesi sudah diperbarui di service
      if (!mounted) return;
      setState(() => _uploadingFoto = false);
      _showInfo('Foto profil dihapus');
    } on ApiException catch (e) {
      if (!mounted) return; 
      setState(() => _uploadingFoto = false);
      await _tanganiError(e);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(),
      endDrawer: const AppEndDrawer(),
      body: RefreshIndicator(
        onRefresh: _muatSemua,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            children: [
              ProfileCard(
                student: _student,
                isUploadingFoto: _uploadingFoto,
                onChangeFoto: _bukaMenuFoto,
              ),
              const SizedBox(height: 28),
              KegiatanSection(
                items: _kegiatan,
                onCatat: () =>
                    catatKegiatan(context, _kegiatanService, _muatKegiatan),
                onItemTap: (i) => bukaKegiatan(
                    context, _kegiatanService, _kegiatan![i], _muatKegiatan),
                onLihatSemua: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const KegiatanPage()),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: DashboardBottomBar(
        onRiwayat: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RiwayatPage()),
        ),
        onCamera: _bukaKamera,
        // Abu-abu selama status belum dimuat atau presensi ditutup.
        cameraAktif:
            _ringkasan != null && (_ringkasan!.presensi?.buka ?? true),
        onBantuan: () => _showInfo('Halaman bantuan menyusul'),
      ),
    );
  }
}
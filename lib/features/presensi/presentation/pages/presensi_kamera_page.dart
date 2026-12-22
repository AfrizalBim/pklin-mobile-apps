import 'dart:io';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../data/models/lokasi_presensi_model.dart';
import '../../data/services/lokasi_service.dart';
import '../../data/services/surat_izin_service.dart';
import '../widgets/konfirmasi_foto_dialog.dart';
import '../widgets/lokasi_gagal_dialog.dart';
import 'presensi_page.dart';

class PresensiKameraPage extends StatefulWidget {
  const PresensiKameraPage({super.key, this.bolehIzin = true});

  /// False saat presensi pulang: tombol surat izin disembunyikan.
  final bool bolehIzin;

  @override
  State<PresensiKameraPage> createState() => _PresensiKameraPageState();
}

class _PresensiKameraPageState extends State<PresensiKameraPage>
    with WidgetsBindingObserver {
  static const _lokasiService = LokasiService();
  static const _suratService = SuratIzinService();

  CameraController? _controller;
  bool _loading = true;
  bool _sibuk = false; // inisialisasi kamera sedang berjalan
  bool _mengambil = false;
  bool _mencariLokasi = false;
  bool _memilihSurat = false;
  String? _pesanError;
  bool _izinDitolak = false;
  bool _menungguPengaturan = false; // pengguna sedang di Pengaturan

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _inisialisasi();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  // Lepas kamera saat app tidak aktif, nyalakan lagi saat kembali.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive) {
      if (controller == null) return;
      setState(() {
        _controller = null;
        _loading = true;
      });
      controller.dispose();
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      if (_menungguPengaturan) {
        _menungguPengaturan = false;
        _coba();
      } else if (_pesanError == null) {
        _inisialisasi();
      }
    }
  }

  Future<void> _inisialisasi() async {
    if (_sibuk) return;
    _sibuk = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _tampilkanError('Kamera tidak ditemukan di perangkat ini.');
        return;
      }
      // Kamera depan (selfie); jika tidak ada, pakai kamera pertama.
      final deskripsi = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        deskripsi,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
        _pesanError = null;
      });
    } on CameraException catch (e) {
      final ditolak = e.code.startsWith('CameraAccess');
      _tampilkanError(
        ditolak
            ? 'Izin kamera belum diberikan. Aktifkan izin kamera di Pengaturan.'
            : 'Kamera tidak dapat dibuka.',
        izinDitolak: ditolak,
      );
    } finally {
      _sibuk = false;
    }
  }

  void _tampilkanError(String pesan, {bool izinDitolak = false}) {
    if (!mounted) return;
    setState(() {
      _controller = null;
      _loading = false;
      _pesanError = pesan;
      _izinDitolak = izinDitolak;
    });
  }

  void _coba() {
    setState(() {
      _loading = true;
      _pesanError = null;
      _izinDitolak = false;
    });
    _inisialisasi();
  }

  /// Membuka halaman pengaturan aplikasi ini (dipakai juga untuk izin kamera).
  Future<void> _bukaPengaturan() async {
    _menungguPengaturan = true;
    final terbuka = await Geolocator.openAppSettings();
    if (terbuka || !mounted) return;
    _menungguPengaturan = false;
    _tampilkanSnackBar('Pengaturan tidak dapat dibuka. Buka secara manual.');
  }

  /// Mengambil lokasi GPS. Jika gagal, tampilkan dialog dan ulangi bila
  /// pengguna memilih "Coba Lagi". Null = dibatalkan pengguna.
  Future<LokasiPresensi?> _tangkapLokasi() async {
    while (mounted) {
      setState(() => _mencariLokasi = true);
      try {
        return await _lokasiService.ambilLokasi();
      } on LokasiException catch (e) {
        if (!mounted) return null;
        setState(() => _mencariLokasi = false);
        final aksi = await showLokasiGagalDialog(context, e.jenis);
        if (aksi != LokasiAksi.cobaLagi) return null;
      } finally {
        if (mounted) setState(() => _mencariLokasi = false);
      }
    }
    return null;
  }

  Future<void> _ambilFoto() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _mengambil ||
        _memilihSurat) {
      return;
    }
    setState(() => _mengambil = true);

    try {
      // Foto disimpan sementara di cache aplikasi (bukan galeri).
      final foto = await controller.takePicture();
      if (!mounted) return;

      final gunakan = await showKonfirmasiFotoDialog(context, foto.path);
      if (!mounted) return;

      if (gunakan == true) {
        final lokasi = await _tangkapLokasi();
        if (!mounted) return;

        if (lokasi != null) {
          // pushReplacement: setelah presensi terkirim, kembali ke dashboard.
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) =>
                  PresensiPage.hadir(fotoPath: foto.path, lokasi: lokasi),
            ),
          );
          return;
        }
        // Pengguna membatalkan pengambilan lokasi: foto dibuang, kamera tetap terbuka.
      }

      // Foto ulang / lokasi dibatalkan: buang foto.
      try {
        await File(foto.path).delete();
      } catch (_) {}
    } on CameraException {
      if (!mounted) return;
      _tampilkanSnackBar('Gagal mengambil foto, coba lagi');
    } finally {
      if (mounted) setState(() => _mengambil = false);
    }
  }

  /// Presensi izin/sakit: pilih surat, lalu langsung ke halaman presensi
  /// tanpa foto dan tanpa lokasi.
  Future<void> _lampirkanSurat() async {
    if (_memilihSurat || _mengambil || _mencariLokasi) return;
    setState(() => _memilihSurat = true);

    try {
      final surat = await _suratService.pilih();
      if (!mounted || surat == null) return; // null = dibatalkan

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => PresensiPage.izin(surat: surat)),
      );
    } on SuratIzinException catch (e) {
      if (!mounted) return;
      _tampilkanSnackBar(e.pesan);
    } finally {
      if (mounted) setState(() => _memilihSurat = false);
    }
  }

  void _tampilkanSnackBar(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final siap = controller != null && controller.value.isInitialized;
    final sibuk = _mengambil || _mencariLokasi || _memilihSurat;

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true, showMenu: false),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              const Text(
                'Posisikan wajah di dalam bingkai, lalu tekan tombol foto.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox.expand(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        siap
                            ? _Preview(controller: controller)
                            : _PreviewPlaceholder(
                                loading: _loading,
                                pesan: _pesanError,
                                onCoba: _coba,
                                onBukaPengaturan:
                                    _izinDitolak ? _bukaPengaturan : null,
                              ),
                        if (_mencariLokasi) const _LokasiOverlay(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _ShutterButton(
                mengambil: _mengambil,
                onTap: siap && !sibuk ? _ambilFoto : null,
              ),
              if (widget.bolehIzin) ...[
                const SizedBox(height: 16),
                // Tetap aktif walau kamera bermasalah (izin ditolak, dsb.).
                _SuratIzinButton(
                  loading: _memilihSurat,
                  onTap: sibuk ? null : _lampirkanSurat,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    final size = controller.value.previewSize!;
    // previewSize berorientasi landscape, tukar untuk potret.
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.height,
        height: size.width,
        child: CameraPreview(controller),
      ),
    );
  }
}

class _PreviewPlaceholder extends StatelessWidget {
  const _PreviewPlaceholder({
    required this.loading,
    required this.pesan,
    required this.onCoba,
    this.onBukaPengaturan,
  });

  final bool loading;
  final String? pesan;
  final VoidCallback onCoba;

  /// Null = tombol pengaturan tidak ditampilkan.
  final VoidCallback? onBukaPengaturan;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE5E7EB),
      padding: const EdgeInsets.all(24),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: AppColors.primary)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.no_photography_outlined,
                    size: 44,
                    color: Color(0xFF9CA3AF),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    pesan ?? 'Kamera tidak tersedia.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (onBukaPengaturan != null)
                    FilledButton(
                      onPressed: onBukaPengaturan,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Buka Pengaturan'),
                    ),
                  TextButton(
                    onPressed: onCoba,
                    child: const Text(
                      'Coba Lagi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _LokasiOverlay extends StatelessWidget {
  const _LokasiOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Mengambil lokasi…',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.mengambil, required this.onTap});

  final bool mengambil;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null && !mengambil ? 0.5 : 1,
        child: Container(
          width: 76,
          height: 76,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.cameraButton,
              shape: BoxShape.circle,
            ),
            child: mengambil
                ? const Padding(
                    padding: EdgeInsets.all(22),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.photo_camera_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
          ),
        ),
      ),
    );
  }
}

class _SuratIzinButton extends StatelessWidget {
  const _SuratIzinButton({required this.loading, required this.onTap});

  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              )
            : const Icon(Icons.attach_file_rounded, size: 20),
        label: const Text(
          'Lampirkan Surat Izin',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
      ),
    );
  }
}
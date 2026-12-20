import 'package:geolocator/geolocator.dart';
import '../models/lokasi_presensi_model.dart';

enum LokasiError {
  layananMati('GPS di perangkat belum aktif. Aktifkan lokasi lalu coba lagi.'),
  izinDitolak('Izin lokasi diperlukan untuk presensi.'),
  izinDitolakPermanen(
    'Izin lokasi ditolak permanen. Aktifkan lewat pengaturan aplikasi.',
  ),
  lokasiPalsu(
    'Lokasi palsu (fake GPS) terdeteksi. Matikan aplikasi lokasi palsu lalu coba lagi.',
  ),
  gagal(
    'Lokasi belum didapat. Coba di tempat terbuka dengan sinyal GPS yang baik.',
  );

  const LokasiError(this.pesan);
  final String pesan;

  /// true = dialog menawarkan tombol "Pengaturan".
  bool get bisaBukaPengaturan =>
      this == layananMati || this == izinDitolakPermanen;
}

class LokasiException implements Exception {
  const LokasiException(this.jenis);
  final LokasiError jenis;
}

class LokasiService {
  const LokasiService();

  /// Mengambil posisi GPS saat ini. Melempar [LokasiException] jika gagal.
  Future<LokasiPresensi> ambilLokasi() async {
    final aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) throw const LokasiException(LokasiError.layananMati);

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.deniedForever) {
      throw const LokasiException(LokasiError.izinDitolakPermanen);
    }
    if (izin == LocationPermission.denied) {
      throw const LokasiException(LokasiError.izinDitolak);
    }
    if (izin == LocationPermission.unableToDetermine) {
      throw const LokasiException(LokasiError.gagal);
    }

    final Position posisi;
    try {
      posisi = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 20),
        ),
      );
    } catch (_) {
      throw const LokasiException(LokasiError.gagal);
    }

    // Hanya terdeteksi di Android. TODO: validasi ulang juga di backend.
    if (posisi.isMocked) throw const LokasiException(LokasiError.lokasiPalsu);

    return LokasiPresensi(
      latitude: posisi.latitude,
      longitude: posisi.longitude,
      akurasiMeter: posisi.accuracy,
      diambilPada: posisi.timestamp,
    );
  }

  /// Membuka pengaturan lokasi (GPS mati) atau pengaturan aplikasi (izin).
  static Future<void> bukaPengaturan(LokasiError jenis) async {
    if (jenis == LokasiError.layananMati) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
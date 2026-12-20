import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/lokasi_presensi_model.dart';

/// Peta statis (terkunci) yang menandai lokasi presensi.
class LokasiMapView extends StatelessWidget {
  const LokasiMapView({super.key, required this.lokasi});

  final LokasiPresensi lokasi;

  // TODO: ganti dengan applicationId final saat sudah ditentukan.
  static const _userAgentPackageName = 'com.example.test_flutter';

  // TODO: server tile publik OpenStreetMap hanya untuk pemakaian ringan.
  // Untuk produksi, pakai penyedia tile sendiri dan ganti URL ini.
  static const _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  @override
  Widget build(BuildContext context) {
    final titik = LatLng(lokasi.latitude, lokasi.longitude);

    // IgnorePointer: peta tidak menerima sentuhan sama sekali, sehingga
    // lokasi tidak bisa digeser dan halaman tetap bisa di-scroll di atas peta.
    return IgnorePointer(
      child: FlutterMap(
        options: MapOptions(
          initialCenter: titik,
          initialZoom: 17,
          backgroundColor: const Color(0xFFE5E7EB), // abu-abu jika tile belum/tidak termuat
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: _tileUrl,
            userAgentPackageName: _userAgentPackageName,
          ),
          CircleLayer(
            circles: [
              CircleMarker(
                point: titik,
                radius: lokasi.akurasiMeter,
                useRadiusInMeter: true,
                color: AppColors.primary.withValues(alpha: 0.15),
                borderColor: AppColors.primary.withValues(alpha: 0.4),
                borderStrokeWidth: 1,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: titik,
                width: 44,
                height: 44,
                // Ujung bawah pin tepat di titik koordinat.
                alignment: Alignment.topCenter,
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 44,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          // Atribusi wajib untuk data OpenStreetMap.
          const RichAttributionWidget(
            attributions: [
              TextSourceAttribution('OpenStreetMap contributors'),
            ],
          ),
        ],
      ),
    );
  }
}
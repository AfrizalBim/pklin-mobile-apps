class LokasiPresensi {
  const LokasiPresensi({
    required this.latitude,
    required this.longitude,
    required this.akurasiMeter,
  });

  final double latitude;
  final double longitude;
  final double akurasiMeter;

  /// Contoh: -6.17540°, 106.82720°
  String get koordinatLabel =>
      '${latitude.toStringAsFixed(5)}°, ${longitude.toStringAsFixed(5)}°';
}
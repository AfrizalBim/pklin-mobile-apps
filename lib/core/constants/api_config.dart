class ApiConfig {
  ApiConfig._();

  /// Default untuk emulator Android (10.0.2.2 = localhost komputer).
  /// HP asli: jalankan dengan
  /// `flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8000/api`
  /// TODO: ganti ke https://domain-produksi/api saat rilis.
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pklin-dbd-team.ethiodeploy.app/api',
    
  );

  static const timeout = Duration(seconds: 15);

  /// Upload foto/surat butuh waktu lebih lama di sinyal lemah.
  static const uploadTimeout = Duration(seconds: 60);
}
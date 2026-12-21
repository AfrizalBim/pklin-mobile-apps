class ApiConfig {
  ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pklin-dbd-team.ethiodeploy.app/api',
    
  );

  static const timeout = Duration(seconds: 15);

  /// Upload foto/surat butuh waktu lebih lama di sinyal lemah.
  static const uploadTimeout = Duration(seconds: 60);
}
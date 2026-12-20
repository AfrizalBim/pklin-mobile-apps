class SuratIzin {
  const SuratIzin({
    required this.path,
    required this.nama,
    required this.ukuranBytes,
  });

  final String path;
  final String nama;
  final int ukuranBytes;

  bool get isPdf => nama.toLowerCase().endsWith('.pdf');

  /// Contoh: 240 KB, 1.8 MB
  String get ukuranLabel {
    if (ukuranBytes < 1024 * 1024) return '${(ukuranBytes / 1024).ceil()} KB';
    return '${(ukuranBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // TODO: tambahkan upload ke API saat endpoint surat izin sudah ditentukan.
}
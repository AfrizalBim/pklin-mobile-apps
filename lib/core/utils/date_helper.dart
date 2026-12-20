import 'package:material_ui/material_ui.dart';

class DateHelper {
  DateHelper._();

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// Contoh: 20 Des 2026
  static String tanggal(DateTime date) =>
      '${date.day} ${_bulan[date.month - 1]} ${date.year}';

  /// Contoh: 20 Desember 2026
  static String tanggalPanjang(DateTime date) =>
      '${date.day} ${namaBulan[date.month - 1]} ${date.year}';

  /// Contoh: Desember 2026
  static String bulanTahun(DateTime date) =>
      '${namaBulan[date.month - 1]} ${date.year}';

  /// Contoh: 08:15
  static String jam(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Ubah "08:15" menjadi TimeOfDay. Null jika formatnya tidak valid.
  static TimeOfDay? parseJam(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }
}
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/services/lokasi_service.dart';

enum LokasiAksi { cobaLagi, batal }

Future<LokasiAksi?> showLokasiGagalDialog(
  BuildContext context,
  LokasiError jenis,
) {
  return showDialog<LokasiAksi>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _LokasiGagalDialog(jenis: jenis),
  );
}

class _LokasiGagalDialog extends StatelessWidget {
  const _LokasiGagalDialog({required this.jenis});

  final LokasiError jenis;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 44,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            const Text(
              'Lokasi belum didapat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              jenis.pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(LokasiAksi.cobaLagi),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(LokasiAksi.batal),
                  child: const Text('Batal'),
                ),
                if (jenis.bisaBukaPengaturan)
                  TextButton(
                    // Dialog tetap terbuka; pengguna kembali lalu tekan "Coba Lagi".
                    onPressed: () => LokasiService.bukaPengaturan(jenis),
                    child: const Text('Pengaturan'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
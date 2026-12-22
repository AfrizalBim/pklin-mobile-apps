import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';

enum FotoProfilAksi { ganti, hapus }

/// Preview foto profil + pilihan Ganti / Hapus. Null jika ditutup tanpa memilih.
Future<FotoProfilAksi?> showFotoProfilSheet(
  BuildContext context, {
  required String? fotoUrl,
}) {
  return showModalBottomSheet<FotoProfilAksi>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _FotoProfilSheet(fotoUrl: fotoUrl),
  );
}

/// True jika pengguna menekan "Hapus".
Future<bool> konfirmasiHapusFoto(BuildContext context) async {
  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus foto profil?'),
      content: const Text('Foto akan dihapus dan diganti gambar bawaan.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return ya ?? false;
}

class _FotoProfilSheet extends StatelessWidget {
  const _FotoProfilSheet({required this.fotoUrl});

  final String? fotoUrl;

  Widget _placeholder() => Container(
        color: const Color(0xFFDDE5F5),
        child: const Center(
          child: Icon(
            Icons.person_rounded,
            size: 96,
            color: Color(0xFF94A3B8),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final url = fotoUrl;
    final adaFoto = url != null && url.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Foto Profil',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 200,
              height: 200,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
              ),
              child: (url != null && url.isNotEmpty)
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : const Center(
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            ),
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: adaFoto ? 'Ganti Foto' : 'Pilih Foto',
              onPressed: () => Navigator.of(context).pop(FotoProfilAksi.ganti),
            ),
            if (adaFoto) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(FotoProfilAksi.hapus),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: const Text('Hapus Foto'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.4),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
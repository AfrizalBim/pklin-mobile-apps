import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/surat_izin_model.dart';

/// Pengganti PresensiPhotoCard pada presensi izin/sakit.
class PresensiSuratCard extends StatelessWidget {
  const PresensiSuratCard({super.key, required this.surat});

  final SuratIzin surat;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 165,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (surat.isPdf)
            const _Placeholder(
              icon: Icons.picture_as_pdf_rounded,
              teks: 'Dokumen PDF',
            )
          else
            Image.file(
              File(surat.path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _Placeholder(
                icon: Icons.broken_image_outlined,
                teks: 'Gambar tidak dapat ditampilkan',
              ),
            ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 10,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _InfoChip(surat: surat),
            ),
          ),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.icon, required this.teks});

  final IconData icon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: const Color(0xFF9CA3AF)),
          const SizedBox(height: 8),
          Text(
            teks,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.surat});

  final SuratIzin surat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.description_outlined,
              size: 14, color: AppColors.icon),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              surat.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.textDark),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            surat.ukuranLabel,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
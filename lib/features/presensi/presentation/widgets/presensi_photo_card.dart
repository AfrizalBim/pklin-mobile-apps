import 'dart:io';
import 'package:material_ui/material_ui.dart';

class PresensiPhotoCard extends StatelessWidget {
  const PresensiPhotoCard({super.key, this.fotoPath});

  /// Path foto hasil kamera. Null = tampil placeholder kosong.
  final String? fotoPath;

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
      child: fotoPath != null
          ? Image.file(File(fotoPath!), 
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 44,
                  color: Color(0xFF9CA3AF),
                ),),)
          : const Center(
              child: Icon(
                Icons.photo_camera_outlined,
                size: 44,
                color: Color(0xFF9CA3AF),
              ),
            ),
    );
  }
}
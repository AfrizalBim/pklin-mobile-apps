import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/kegiatan_model.dart';

class KegiatanSection extends StatelessWidget {
  const KegiatanSection({
    super.key,
    required this.items,
    required this.onCatat,
  });

  final List<KegiatanModel> items;
  final VoidCallback onCatat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Kegiatan PKL',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: onCatat,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.catatButton,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Catat',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              const _TableRow(
                nama: 'NAMA KEGIATAN',
                tanggal: 'TANGGAL',
                jam: 'JAM',
                isHeader: true,
              ),
              if (items.isEmpty)
                const SizedBox(
                  height: 120,
                  child: Center(
                    child: Text(
                      'Belum ada kegiatan',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                )
              else
                for (final item in items)
                  _TableRow(
                    nama: item.nama,
                    tanggal: item.tanggal,
                    jam: item.jam,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.nama,
    required this.tanggal,
    required this.jam,
    this.isHeader = false,
  });

  final String nama;
  final String tanggal;
  final String jam;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    final style = isHeader
        ? const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Color(0xFF374151),
          )
        : const TextStyle(fontSize: 13, color: AppColors.textDark);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: isHeader ? 14 : 12),
      decoration: BoxDecoration(
        color: isHeader ? AppColors.tableHeader : Colors.transparent,
        border: isHeader
            ? null
            : const Border(bottom: BorderSide(color: AppColors.field)),
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(nama, style: style)),
          Expanded(flex: 4, child: Text(tanggal, style: style)),
          Expanded(
            flex: 2,
            child: Text(jam, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
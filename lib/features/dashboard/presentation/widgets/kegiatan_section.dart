import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/kegiatan_model.dart';

class KegiatanSection extends StatelessWidget {
    const KegiatanSection({
    super.key,
    required this.items,
    required this.onCatat,
    required this.onItemTap,
    required this.onLihatSemua,
  });

  /// Null = belum dimuat.
  final List<KegiatanModel>? items;
  final VoidCallback onCatat;
  final VoidCallback onLihatSemua;

  /// Dipanggil dengan index item yang diketuk.
  final ValueChanged<int> onItemTap;

  @override
  Widget build(BuildContext context) {
    final data = items;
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
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const _TableRow(
                  nama: 'NAMA KEGIATAN',
                  tanggal: 'TANGGAL',
                  jam: 'JAM',
                  isHeader: true,
                ),
                                if (data == null)
                  const SizedBox(
                    height: 120,
                    child: Center(child: Text('-')),
                  )
                else if (data.isEmpty)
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
                  for (var i = 0; i < data.length; i++)
                    _TableRow(
                      nama: data[i].nama,
                      tanggal: data[i].tanggal,
                      jam: data[i].jam,
                      onTap: () => onItemTap(i),
                    ),
              ],
            ),
          ),
        ),
        if (data != null && data.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              'Ketuk kegiatan untuk melihat detail',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: onLihatSemua,
            child: const Text(
              'Lihat Semua Kegiatan',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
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
    this.onTap,
  });

  final String nama;
  final String tanggal;
  final String jam;
  final bool isHeader;
  final VoidCallback? onTap;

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

    final row = Row(
      children: [
        Expanded(
          flex: 5,
          child: Text(
            nama,
            style: style,
            maxLines: isHeader ? 1 : 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(flex: 4, child: Text(tanggal, style: style)),
        Expanded(
          flex: 2,
          child: Text(jam, style: style, textAlign: TextAlign.end),
        ),
      ],
    );

    if (isHeader) {
      return Container(
        color: AppColors.tableHeader,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: row,
      );
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.field)),
        ),
        child: row,
      ),
    );
  }
}
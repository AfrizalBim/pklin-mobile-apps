import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../data/dummy/dummy_riwayat_data.dart';
import '../widgets/sheet_pilih_bulan.dart';
import '../widgets/riwayat_item.dart';
import '../widgets/riwayat_summary_card.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month);
  }

  Future<void> _pilihBulan() async {
    final picked = await showMonthPickerSheet(context, selected: _selected);
    if (picked != null) setState(() => _selected = picked);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isBulanIni = _selected.year == now.year && _selected.month == now.month;

    // TODO: ganti dengan data dari API berdasarkan bulan yang dipilih
    final data = dummyRiwayat
        .where((e) =>
            e.tanggal.year == _selected.year &&
            e.tanggal.month == _selected.month)
        .toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal)); // terbaru di atas

    final totalHadir =
        data.where((e) => e.status == StatusPresensi.hadir).length;

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true),
      endDrawer: const AppEndDrawer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          RiwayatSummaryCard(
            totalHadir: totalHadir,
            bulan: DateHelper.bulanTahun(_selected),
            isBulanIni: isBulanIni,
            onBulanTap: _pilihBulan,
          ),
          const SizedBox(height: 20),
          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 80),
              child: Center(
                child: Text(
                  'Belum ada riwayat presensi\ndi ${DateHelper.bulanTahun(_selected)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    height: 1.5,
                  ),
                ),
              ),
            )
          else
            for (final item in data) ...[
              RiwayatItem(data: item),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
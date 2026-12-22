import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/utils/date_helper.dart';
import '../../../../core/widgets/app_end_drawer.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/models/presensi_model.dart';
import '../../data/services/riwayat_service.dart';
import '../widgets/riwayat_item.dart';
import '../widgets/riwayat_summary_card.dart';
import '../widgets/sheet_pilih_bulan.dart';

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final _service = RiwayatService();
  late DateTime _selected;

  List<PresensiModel>? _data; // null = belum dimuat
  String? _error;
  int _permintaan = 0; // abaikan respons bulan yang sudah ditinggalkan

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month);
    _muat();
  }

  Future<void> _muat() async {
    final id = ++_permintaan;
    setState(() => _error = null);
    try {
      final hasil = await _service.ambil(_selected);
      if (!mounted || id != _permintaan) return;
      setState(() => _data = hasil);
    } on ApiException catch (e) {
      if (!mounted || id != _permintaan) return;
      if (e.isUnauthorized) {
        await AuthSession.instance.signOut();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
        );
        return;
      }
      setState(() => _error = e.message);
    }
  }

  Future<void> _pilihBulan() async {
    final picked = await showMonthPickerSheet(context, selected: _selected);
    if (picked == null || !mounted) return;
    setState(() {
      _selected = picked;
      _data = null;
    });
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isBulanIni = _selected.year == now.year && _selected.month == now.month;
    final data = _data;

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true, title: 'Riwayat Presensi'),
      endDrawer: const AppEndDrawer(),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            RiwayatSummaryCard(
              totalHadir: data
                  ?.where((e) => e.status == StatusPresensi.hadir)
                  .length,
              bulan: DateHelper.bulanTahun(_selected),
              isBulanIni: isBulanIni,
              onBulanTap: _pilihBulan,
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error),
              ),
              TextButton(onPressed: _muat, child: const Text('Coba Lagi')),
              const SizedBox(height: 12),
            ],
            if (data == null && _error == null)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (data != null && data.isEmpty)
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
            else if (data != null)
              for (final item in data) ...[
                RiwayatItem(data: item),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}
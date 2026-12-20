import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../../dashboard/data/dummy/dummy_dashboard_data.dart';
import '../../data/models/lokasi_presensi_model.dart';
import '../widgets/presensi_location_card.dart';
import '../widgets/presensi_photo_card.dart';
import '../widgets/presensi_student_card.dart';
import '../widgets/status_selector.dart';


class PresensiPage extends StatefulWidget {
  const PresensiPage({super.key, this.fotoPath, this.lokasi});

  /// Diisi nanti dari hasil kamera. Null = placeholder kosong.
  final String? fotoPath;

  final LokasiPresensi? lokasi;

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  final _noteController = TextEditingController();
  StatusPresensi _status = StatusPresensi.hadir;
  bool _isLoading = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _onKirim() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    // TODO: kirim foto, lokasi (widget.lokasi: lat, lng, akurasi, waktu),
    // status, dan catatan ke API
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Presensi ${_status.label} terkirim')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true, showMenu: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PresensiPhotoCard(fotoPath: widget.fotoPath),
            const SizedBox(height: 16),
            const PresensiStudentCard(student: dummyStudent),
            const SizedBox(height: 16),
            PresensiLocationCard(coordinateLabel: widget.lokasi?.koordinatLabel),
            const SizedBox(height: 20),
            const _SectionLabel('Status Kehadiran'),
            const SizedBox(height: 8),
            StatusSelector(
              value: _status,
              onChanged: (s) => setState(() => _status = s),
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Catatan (Opsional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              minLines: 3,
              maxLines: 3,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'catatan',
                hintStyle: const TextStyle(color: AppColors.textGrey),
                filled: true,
                fillColor: AppColors.field,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 36),
            PrimaryButton(
              label: 'Kirim',
              isLoading: _isLoading,
              onPressed: _onKirim,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.icon,
        ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/pkl_app_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../shared/enums/status_presensi.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/services/presensi_service.dart';
import '../../../dashboard/data/dummy/dummy_dashboard_data.dart';
import '../../data/models/lokasi_presensi_model.dart';
import '../../data/models/surat_izin_model.dart';
import '../widgets/presensi_location_card.dart';
import '../widgets/presensi_photo_card.dart';
import '../widgets/presensi_student_card.dart';
import '../widgets/presensi_surat_card.dart';
import '../widgets/status_selector.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../../dashboard/data/models/student_model.dart';

class PresensiPage extends StatefulWidget {
  /// Presensi hadir: foto selfie dari kamera + lokasi GPS otomatis.
  /// Status otomatis "Hadir", tidak ada pilihan status.
  const PresensiPage.hadir({super.key, this.fotoPath, this.lokasi})
      : surat = null;

  /// Presensi izin/sakit: surat izin menggantikan foto, lokasi nonaktif,
  /// dan pengguna memilih status Izin atau Sakit.
  const PresensiPage.izin({super.key, required SuratIzin this.surat})
      : fotoPath = null,
        lokasi = null;

  /// Foto hasil kamera. Null = placeholder kosong.
  final String? fotoPath;

  /// Lokasi hasil GPS. Tidak ada kontrol untuk mengubahnya.
  final LokasiPresensi? lokasi;

  /// Surat izin terlampir. Non-null = mode izin/sakit.
  final SuratIzin? surat;

  @override
  State<PresensiPage> createState() => _PresensiPageState();
}

class _PresensiPageState extends State<PresensiPage> {
  static const _opsiIzin = [StatusPresensi.izin, StatusPresensi.sakit];

  final _noteController = TextEditingController();
  final _service = PresensiService();
  late StatusPresensi _status =
      widget.surat != null ? StatusPresensi.izin : StatusPresensi.hadir;
  bool _isLoading = false;

    @override
  void dispose() {
    _noteController.dispose();
    unawaited(_hapusBerkasSementara());
    super.dispose();
  }

  /// Foto kamera dan salinan surat hanya sementara; arsip ada di server.
  Future<void> _hapusBerkasSementara() async {
    try {
      final fotoPath = widget.fotoPath;
      if (fotoPath != null) await File(fotoPath).delete();
      if (widget.surat != null) await FilePicker.clearTemporaryFiles();
    } catch (_) {
      // Sudah terhapus atau tidak bisa dihapus: abaikan.
    }
  }

  Future<void> _onKirim() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final fotoPath = widget.fotoPath;
    final lokasi = widget.lokasi;
    final surat = widget.surat;
    final catatan = _noteController.text.trim();

    if (surat == null && (fotoPath == null || lokasi == null)) {
      _showError('Foto atau lokasi belum lengkap. Ulangi dari kamera.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final pesan = surat != null
          ? await _service.kirimIzin(
              surat: surat,
              status: _status,
              catatan: catatan,
            )
          : await _service.kirimHadir(
              fotoPath: fotoPath!,
              lokasi: lokasi!,
              catatan: catatan,
            );

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(pesan)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError(e.message);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final surat = widget.surat;
    final user = AuthSession.instance.user;
    final student = user == null ? dummyStudent : StudentModel.fromAuthUser(user);

    return Scaffold(
      backgroundColor: AppColors.dashboardBg,
      appBar: const PklAppBar(showBack: true, showMenu: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (surat != null)
              PresensiSuratCard(surat: surat)
            else
              PresensiPhotoCard(fotoPath: widget.fotoPath),
            const SizedBox(height: 16),
            PresensiStudentCard(student: student),
            const SizedBox(height: 16),
            PresensiLocationCard(lokasi: widget.lokasi, aktif: surat == null),
            if (surat != null) ...[
              const SizedBox(height: 20),
              const _SectionLabel('Status Kehadiran'),
              const SizedBox(height: 8),
              StatusSelector(
                options: _opsiIzin,
                value: _status,
                onChanged: (s) => setState(() => _status = s),
              ),
            ],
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
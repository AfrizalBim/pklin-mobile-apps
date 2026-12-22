import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_helper.dart';
import '../../data/models/kegiatan_model.dart';

/// Pop up form catat / edit kegiatan.
/// [initial] null = catat baru, terisi = mode edit.
/// Mengembalikan KegiatanModel, atau null jika dibatalkan.
Future<KegiatanModel?> showKegiatanFormDialog(
  BuildContext context, {
  KegiatanModel? initial,
}) {
  return showDialog<KegiatanModel>(
    context: context,
    builder: (_) => _KegiatanFormDialog(initial: initial),
  );
}

class _KegiatanFormDialog extends StatefulWidget {
  const _KegiatanFormDialog({this.initial});

  final KegiatanModel? initial;

  @override
  State<_KegiatanFormDialog> createState() => _KegiatanFormDialogState();
}

class _KegiatanFormDialogState extends State<_KegiatanFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late TimeOfDay _jam;
  late final String _tanggal;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _namaController = TextEditingController(text: initial?.nama ?? '');
    _jam = (initial != null ? DateHelper.parseJam(initial.jam) : null) ??
        TimeOfDay.now();
    // Tanggal otomatis dari hari ini; saat edit, tanggal asli dipertahankan.
    _tanggal = initial?.tanggal ?? DateHelper.tanggal(DateTime.now());
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  Future<void> _pickJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _jam,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _jam = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      KegiatanModel(
        nama: _namaController.text.trim(),
        tanggal: _tanggal,
        jam: DateHelper.jam(_jam),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEdit ? 'Edit Kegiatan' : 'Catat Kegiatan',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 20),
              const _FieldLabel('Tanggal (otomatis)'),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.chip,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.icon),
                    const SizedBox(width: 10),
                    Text(
                      _tanggal,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Isi Kegiatan'),
              TextFormField(
                controller: _namaController,
                minLines: 3,
                maxLines: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: _fieldDecoration('Contoh: Instalasi kabel LAN'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Isi kegiatan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Jam Kegiatan'),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickJam,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.field,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 20, color: AppColors.icon),
                      const SizedBox(width: 10),
                      Text(
                        '${DateHelper.jam(_jam)} WIB',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.icon),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textDark,
                          side: const BorderSide(color: AppColors.divider),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          _isEdit ? 'Perbarui' : 'Simpan',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    OutlineInputBorder border([Color? color, double width = 0]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: color == null
              ? BorderSide.none
              : BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 14),
      filled: true,
      fillColor: AppColors.field,
      contentPadding: const EdgeInsets.all(16),
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(AppColors.error, 1),
      focusedErrorBorder: border(AppColors.error, 1.5),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }
}
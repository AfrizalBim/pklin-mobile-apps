import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exception.dart';
import '../../../auth/data/services/auth_session.dart';
import '../../../auth/presentation/pages/login_page.dart';
import '../../data/models/kegiatan_model.dart';
import '../../data/services/kegiatan_service.dart';
import 'kegiatan_detail_dialog.dart';
import 'kegiatan_form_dialog.dart';

/// Token dicabut / kedaluwarsa: kembali ke halaman login.
Future<void> keHalamanLogin(BuildContext context) async {
  await AuthSession.instance.signOut();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (_) => false,
  );
}

Future<void> catatKegiatan(
  BuildContext context,
  KegiatanService service,
  VoidCallback onBerubah,
) async {
  final input = await showKegiatanFormDialog(context);
  if (input == null || !context.mounted) return;
  await _jalankan(context, () => service.tambah(input),
      'Kegiatan berhasil dicatat', onBerubah);
}

/// Detail, lalu edit atau hapus.
Future<void> bukaKegiatan(
  BuildContext context,
  KegiatanService service,
  KegiatanModel item,
  VoidCallback onBerubah,
) async {
  final id = item.id;
  if (id == null) return;
  final aksi = await showKegiatanDetailDialog(context, item);
  if (aksi == null || !context.mounted) return;

  switch (aksi) {
    case KegiatanAction.edit:
      final input = await showKegiatanFormDialog(context, initial: item);
      if (input == null || !context.mounted) return;
      await _jalankan(context, () => service.ubah(id, input),
          'Kegiatan berhasil diperbarui', onBerubah);
    case KegiatanAction.hapus:
      final yakin = await showHapusKegiatanConfirm(context, item);
      if (yakin != true || !context.mounted) return;
      await _jalankan(
          context, () => service.hapus(id), 'Kegiatan dihapus', onBerubah);
  }
}

Future<void> _jalankan(
  BuildContext context,
  Future<void> Function() aksi,
  String pesanSukses,
  VoidCallback onBerubah,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await aksi();
    if (!context.mounted) return;
    onBerubah();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesanSukses)));
  } on ApiException catch (e) {
    if (!context.mounted) return;
    if (e.isUnauthorized) {
      await keHalamanLogin(context);
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(e.message),
        // Isian tidak hilang: bisa dikirim ulang.
        action: SnackBarAction(
          label: 'Coba Lagi',
          onPressed: () {
            if (context.mounted) {
              _jalankan(context, aksi, pesanSukses, onBerubah);
            }
          },
        ),
      ));
  }
}
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../widgets/login_card.dart';
import '../widgets/login_footer.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // TODO: sambungkan ke alur reset kata sandi saat backend menyediakannya.
  // Sementara, arahkan siswa ke admin.
  void _onForgotPassword(BuildContext context) => _showMessage(
    context,
    'Hubungi admin sekolah untuk mengatur ulang kata sandi.',
  );

  // TODO: buka kontak admin (WhatsApp/telepon) dengan url_launcher;
  // nomor sebaiknya diambil dari backend atau konfigurasi.
  void _onContactAdmin(BuildContext context) =>
      _showMessage(context, 'Kontak admin sekolah belum tersedia');

  // TODO: sambungkan ke halaman in-app atau URL saat kontennya tersedia.
  void _onFooterTap(BuildContext context, String label) =>
      _showMessage(context, '$label belum tersedia');

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: AppColors.dashboardBg, // agar card putih terlihat jelas
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    // batasi lebar agar tetap rapi di tablet / web
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: LoginCard(
                      onForgotPassword: () => _onForgotPassword(context),
                      onContactAdmin: () => _onContactAdmin(context),
                    ),
                  ),
                ),
              ),
            ),
            // Disembunyikan saat keyboard terbuka agar form tetap lega.
            if (!keyboardOpen)
              LoginFooter(onLinkTap: (label) => _onFooterTap(context, label)),
          ],
        ),
      ),
    );
  }
}

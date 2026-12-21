import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../data/services/auth_service.dart';
import 'login_page.dart';

/// Halaman awal: cek token tersimpan, lalu arahkan ke Dashboard atau Login.
class AuthGatePage extends StatefulWidget {
  const AuthGatePage({super.key});

  @override
  State<AuthGatePage> createState() => _AuthGatePageState();
}

class _AuthGatePageState extends State<AuthGatePage> {
  final _authService = AuthService();
  String? _error;

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    if (_error != null) setState(() => _error = null);

    try {
      final loggedIn = await _authService.restoreSession();
      if (!mounted) return;
      _goTo(loggedIn ? const DashboardPage() : const LoginPage());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  void _goTo(Widget page) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AppAssets.logo,
                    width: 110,
                    height: 110,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.fact_check_rounded,
                      size: 56,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (error == null)
                    const CircularProgressIndicator()
                  else ...[
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 40,
                      color: AppColors.textGrey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(label: 'Coba lagi', onPressed: _restore),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => _goTo(const LoginPage()),
                      child: const Text('Ke halaman masuk'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import 'login_form.dart';
import 'login_header.dart';

/// Card putih berisi header, form, dan teks bantuan admin.
class LoginCard extends StatelessWidget {
  const LoginCard({
    super.key,
    required this.onForgotPassword,
    required this.onContactAdmin,
  });

  final VoidCallback onForgotPassword;
  final VoidCallback onContactAdmin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const LoginHeader(),
          const SizedBox(height: 24),
          LoginForm(onForgotPassword: onForgotPassword),
          const SizedBox(height: 20),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),
          _HelpText(onContactAdmin: onContactAdmin),
        ],
      ),
    );
  }
}

class _HelpText extends StatelessWidget {
  const _HelpText({required this.onContactAdmin});

  final VoidCallback onContactAdmin;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        const Text(
          'Butuh bantuan login?',
          style: TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),
        InkWell(
          onTap: onContactAdmin,
          borderRadius: BorderRadius.circular(4),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Hubungi Admin Sekolah',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
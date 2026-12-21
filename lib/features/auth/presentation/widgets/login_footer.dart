import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';

/// Footer halaman login: tautan bantuan + hak cipta.
class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key, required this.onLinkTap});

  /// Dipanggil dengan label tautan yang ditekan.
  final void Function(String label) onLinkTap;

  static const _links = ['Kebijakan Privasi', 'Syarat & Ketentuan', 'Bantuan'];

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 18,
            runSpacing: 2,
            children: [
              for (final label in _links)
                InkWell(
                  onTap: () => onLinkTap(label),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 6,
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '© $year PKLin',
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}
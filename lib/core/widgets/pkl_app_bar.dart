import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class PklAppBar extends StatelessWidget implements PreferredSizeWidget {
   const PklAppBar({
    super.key,
    this.showBack = false,
    this.showMenu = true,
    this.title,
  });

  final String? title;

  /// true = tampilkan tombol panah kembali di kiri
  final bool showBack;

  /// true = tampilkan ikon hamburger di kanan (butuh endDrawer di Scaffold)
  final bool showMenu;

  @override
  Size get preferredSize => const Size.fromHeight(57);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.dashboardBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 28),
              color: AppColors.textDark,
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      centerTitle: false,
      titleSpacing: 0,
      title: title == null
          ? null
          : Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
      actions: showMenu
          ? [
              Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu_rounded, size: 30),
                  color: AppColors.textDark,
                  onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                ),
              ),
              const SizedBox(width: 8),
            ]
          : null,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.divider),
      ),
    );
  }
}
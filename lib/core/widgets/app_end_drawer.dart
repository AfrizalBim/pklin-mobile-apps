import 'package:material_ui/material_ui.dart';
import '../../features/auth/data/services/auth_service.dart';
import '../../features/auth/presentation/pages/login_page.dart';

class AppEndDrawer extends StatelessWidget {
  const AppEndDrawer({super.key});

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await AuthService().logout();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const ListTile(
              title: Text(
                'Menu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Keluar'),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }
}
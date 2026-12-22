import 'package:material_ui/material_ui.dart';
import 'core/navigation/app_route_observer.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/auth_gate_page.dart';

class PklinApp extends StatelessWidget {
  const PklinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PKLin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      navigatorObservers: [appRouteObserver],
      home: const AuthGatePage(),
    );
  }
}
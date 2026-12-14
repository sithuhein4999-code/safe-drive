import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/responsive/responsive.dart';
import 'package:safe_drive/screens/admin/authentication/admin_login_screen.dart';
import 'package:safe_drive/screens/mobile/splash/splash_screen.dart';

/// Chooses the appropriate entry experience for the current viewport.
///
/// Wide browser windows open the administrator portal; phones, tablets and
/// narrow browser windows open the driver splash screen. This is presentation
/// routing only and does not perform authentication.
class AppEntryScreen extends StatelessWidget {
  const AppEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (Responsive.shouldOpenAdminEntry(context)) {
      return const AdminLoginScreen();
    }
    return const SplashScreen();
  }
}

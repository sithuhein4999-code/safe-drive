import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/app/app_routes.dart';
import 'package:safe_drive/app/app_theme.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/localization/app_localizations.dart';

/// Root application widget shared by Android, iOS and Flutter Web.
///
/// The same widget tree powers both audiences:
/// * phones and narrow browsers receive the driver/public-user experience,
/// * wide browsers open the administrator dashboard.
class SafeDriveApp extends StatelessWidget {
  const SafeDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: AppStrings.language,
      builder: (context, _, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,
          initialRoute: AppRoutes.entry,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          onUnknownRoute: AppRoutes.onUnknownRoute,
        );
      },
    );
  }
}

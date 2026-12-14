import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/screens/admin/accident_management/accident_management_screen.dart';
import 'package:safe_drive/screens/admin/authentication/admin_login_screen.dart';
import 'package:safe_drive/screens/admin/dashboard/admin_dashboard_screen.dart';
import 'package:safe_drive/screens/admin/emergency_management/emergency_management_screen.dart';
import 'package:safe_drive/screens/admin/hazard_management/hazard_management_screen.dart';
import 'package:safe_drive/screens/admin/notification_management/notification_management_screen.dart';
import 'package:safe_drive/screens/admin/reports/reports_screen.dart';
import 'package:safe_drive/screens/admin/user_management/user_management_screen.dart';
import 'package:safe_drive/screens/admin/vehicle_management/vehicle_management_screen.dart';
import 'package:safe_drive/screens/entry/app_entry_screen.dart';
import 'package:safe_drive/screens/mobile/accident_report/accident_report_screen.dart';
import 'package:safe_drive/screens/mobile/announcements/traffic_announcements_screen.dart';
import 'package:safe_drive/screens/mobile/authentication/login_screen.dart';
import 'package:safe_drive/screens/mobile/authentication/register_screen.dart';
import 'package:safe_drive/screens/mobile/driving_history/driving_history_screen.dart';
import 'package:safe_drive/screens/mobile/emergency/emergency_screen.dart';
import 'package:safe_drive/screens/mobile/home/home_screen.dart';
import 'package:safe_drive/screens/mobile/nearby_hospitals/nearby_hospitals_screen.dart';
import 'package:safe_drive/screens/mobile/profile/profile_screen.dart';
import 'package:safe_drive/screens/mobile/road_hazard/road_hazard_screen.dart';
import 'package:safe_drive/screens/mobile/safe_map/safe_map_screen.dart';
import 'package:safe_drive/screens/mobile/safety_score/safety_score_screen.dart';
import 'package:safe_drive/screens/mobile/safety_tips/safety_tips_screen.dart';
import 'package:safe_drive/screens/mobile/speed_monitor/speed_monitor_screen.dart';
import 'package:safe_drive/screens/mobile/splash/splash_screen.dart';

/// Central route table shared by the mobile app and administrator dashboard.
abstract final class AppRoutes {
  // Entry and mobile routes.
  static const String entry = '/';
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String safeMap = '/safe-map';
  static const String speedMonitor = '/speed-monitor';
  static const String emergency = '/emergency';
  static const String accidentReport = '/accident-report';
  static const String roadHazard = '/road-hazard';
  static const String drivingHistory = '/driving-history';
  static const String safetyScore = '/safety-score';
  static const String safetyTips = '/safety-tips';
  static const String nearbyHospitals = '/nearby-hospitals';
  static const String trafficAnnouncements = '/traffic-announcements';
  static const String profile = '/profile';

  // Administrator routes.
  static const String adminLogin = '/admin/login';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminUsers = '/admin/users';
  static const String adminVehicles = '/admin/vehicles';
  static const String adminAccidents = '/admin/accidents';
  static const String adminHazards = '/admin/hazards';
  static const String adminEmergency = '/admin/emergency';
  static const String adminNotifications = '/admin/notifications';
  static const String adminReports = '/admin/reports';

  static final Map<String, WidgetBuilder> _routes = {
    entry: (context) => const AppEntryScreen(),
    splash: (context) => const SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    home: (context) => const HomeScreen(),
    safeMap: (context) => const SafeMapScreen(),
    speedMonitor: (context) => const SpeedMonitorScreen(),
    emergency: (context) => const EmergencyScreen(),
    accidentReport: (context) => const AccidentReportScreen(),
    roadHazard: (context) => const RoadHazardScreen(),
    drivingHistory: (context) => const DrivingHistoryScreen(),
    safetyScore: (context) => const SafetyScoreScreen(),
    safetyTips: (context) => const SafetyTipsScreen(),
    nearbyHospitals: (context) => const NearbyHospitalsScreen(),
    trafficAnnouncements: (context) => const TrafficAnnouncementsScreen(),
    profile: (context) => const ProfileScreen(),
    adminLogin: (context) => const AdminLoginScreen(),
    adminDashboard: (context) => const AdminDashboardScreen(),
    adminUsers: (context) => const UserManagementScreen(),
    adminVehicles: (context) => const VehicleManagementScreen(),
    adminAccidents: (context) => const AccidentManagementScreen(),
    adminHazards: (context) => const HazardManagementScreen(),
    adminEmergency: (context) => const EmergencyManagementScreen(),
    adminNotifications: (context) => const NotificationManagementScreen(),
    adminReports: (context) => const ReportsScreen(),
  };

  /// All public route names, useful for tests and future deep links.
  static List<String> get routeNames => List.unmodifiable(_routes.keys);

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = _routes[settings.name];
    if (builder == null) {
      return onUnknownRoute(settings);
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }

  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => _RouteNotFoundScreen(routeName: settings.name),
    );
  }
}

/// Safe fallback when a named route is not registered.
class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen({this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.explore_off_outlined,
                  size: 46,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 14),
                const Text(
                  'That screen is not available',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  routeName == null
                      ? 'The requested route could not be found.'
                      : 'The route "$routeName" could not be found.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.entry,
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.home_outlined, size: 18),
                  label: const Text('Return to Safe Drive'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

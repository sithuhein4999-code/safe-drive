/// Configuration for the future ASP.NET Core Web API.
///
/// Pass a deployment URL at build time:
/// `flutter run --dart-define=SAFE_DRIVE_API_URL=https://api.example.com/api`
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'SAFE_DRIVE_API_URL',
    defaultValue: 'http://localhost:5000/api',
  );

  static const Duration requestTimeout = Duration(seconds: 20);

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Core resources
  static const String users = '/users';
  static const String vehicles = '/vehicles';
  static const String accidents = '/accidents';
  static const String roadHazards = '/road-hazards';
  static const String notifications = '/notifications';
  static const String emergencyContacts = '/emergency-contacts';
  static const String hospitals = '/hospitals';
  static const String safetyTips = '/safety-tips';
  static const String trips = '/trips';
  static const String sos = '/sos';
  static const String uploadsRegistration = '/uploads/registration';

  // Reporting
  static const String dashboardSummary = '/reports/dashboard';
  static const String accidentReport = '/reports/accidents';
  static const String safetyReport = '/reports/safety';
  static const String emergencyReport = '/reports/emergency';
}

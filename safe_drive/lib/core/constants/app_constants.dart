/// Product-wide static values.
abstract final class AppConstants {
  static const String appName = 'Safe Drive';
  static const String appTagline = 'Smarter roads. Safer journeys.';
  static const String projectTitle =
      'Safe Drive - A Smart Road Safety and Accident Prevention System for Taungoo';
  static const String serviceArea = 'Taungoo, Bago Region, Myanmar';
  static const String supportEmail = 'support@safedrive.local';
  static const String appVersion = '1.0.0';
  static const int defaultSpeedLimitKph = 40;

  static const String locationFeatureNote =
      'Live GPS, map tiles and turn-by-turn assistance are intentionally '
      'disabled in this preview.';

  static const String emergencyFeatureNote =
      'Emergency dispatch is not connected yet. This preview never sends a '
      'real emergency request.';

  static const String backendNote =
      'Preview interface. Live data will come from the ASP.NET Core Web API '
      'and MySQL backend.';
}

/// Consistent spacing and radii used across both experiences.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;

  static const double radiusSm = 14;
  static const double radiusMd = 18;
  static const double radiusLg = 24;
  static const double radiusXl = 32;
}

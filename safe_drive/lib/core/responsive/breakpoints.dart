/// Shared responsive breakpoints.
///
/// These thresholds are intentionally centralised so mobile, tablet and web
/// layouts evolve together.
abstract final class Breakpoints {
  static const double mobile = 640;
  static const double tablet = 1024;
  static const double desktop = 1280;
  static const double contentMaxWidth = 1440;
  static const double mobileContentMaxWidth = 760;
}

enum LayoutSize { mobile, tablet, desktop }

extension LayoutSizeX on LayoutSize {
  bool get isMobile => this == LayoutSize.mobile;
  bool get isTablet => this == LayoutSize.tablet;
  bool get isDesktop => this == LayoutSize.desktop;

  /// Three-column admin cards start at this width.
  bool get hasRoomForThreeColumns => this == LayoutSize.desktop;
}

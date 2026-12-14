import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:safe_drive/core/responsive/breakpoints.dart';

/// Responsive helpers shared by mobile and web screens.
abstract final class Responsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static LayoutSize sizeOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < Breakpoints.mobile) {
      return LayoutSize.mobile;
    }
    if (width < Breakpoints.tablet) {
      return LayoutSize.tablet;
    }
    return LayoutSize.desktop;
  }

  static bool isMobile(BuildContext context) =>
      width(context) < Breakpoints.mobile;

  static bool isTablet(BuildContext context) =>
      width(context) >= Breakpoints.mobile &&
      width(context) < Breakpoints.tablet;

  static bool isDesktop(BuildContext context) =>
      width(context) >= Breakpoints.tablet;

  /// On Flutter Web, desktop-sized browsers open the admin experience.
  /// Native mobile builds always open the driver experience.
  static bool shouldOpenAdminEntry(BuildContext context) =>
      kIsWeb && width(context) >= Breakpoints.tablet;

  /// Returns a value based on the current layout size.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    return switch (sizeOf(context)) {
      LayoutSize.mobile => mobile,
      LayoutSize.tablet => tablet ?? mobile,
      LayoutSize.desktop => desktop ?? tablet ?? mobile,
    };
  }
}

/// Small builder that avoids repeating `MediaQuery.sizeOf` in feature screens.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, LayoutSize size) builder;

  @override
  Widget build(BuildContext context) {
    return builder(context, Responsive.sizeOf(context));
  }
}

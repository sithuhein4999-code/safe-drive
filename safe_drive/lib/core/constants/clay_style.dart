import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';

/// Refined Claymorphism surface helpers shared by mobile and admin screens.
///
/// Each surface combines generous rounded corners, a soft top-left specular
/// highlight, a tinted bottom-right drop shadow, and a subtle glossy rim so
/// cards and controls feel tactile while keeping road-safety data crisp.
abstract final class ClayStyle {
  /// Elevated light clay surface for cards, panels and floating containers.
  static BoxDecoration surface({
    Color color = AppColors.surface,
    double radius = AppSpacing.radiusLg,
    Color? borderColor,
    double depth = 1.0,
    Gradient? gradient,
  }) {
    final topTint = Color.lerp(color, Colors.white, 0.55) ?? color;
    final bottomTint =
        Color.lerp(color, AppColors.background, 0.22) ?? color;

    return BoxDecoration(
      color: gradient == null ? color : null,
      gradient: gradient ??
          LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topTint, color, bottomTint],
          ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppColors.clayRim,
        width: 1.4,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.clayShadow.withValues(alpha: 0.14 * depth),
          blurRadius: 20 * depth,
          spreadRadius: -2,
          offset: Offset(5 * depth, 9 * depth),
        ),
        BoxShadow(
          color: AppColors.clayHighlight.withValues(alpha: 0.92),
          blurRadius: 12 * depth,
          spreadRadius: 0,
          offset: Offset(-4 * depth, -4 * depth),
        ),
      ],
    );
  }

  /// Soft colored clay pill or button with a matching ambient drop shadow.
  static BoxDecoration tinted({
    required Color color,
    double radius = AppSpacing.radiusMd,
    double depth = 1.0,
    Color? borderColor,
  }) {
    final lightStop = Color.lerp(color, Colors.white, 0.22) ?? color;
    final deepStop = Color.lerp(color, AppColors.primaryDark, 0.14) ?? color;

    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [lightStop, color, deepStop],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? Colors.white.withValues(alpha: 0.32),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.32 * depth),
          blurRadius: 16 * depth,
          spreadRadius: -2,
          offset: Offset(3 * depth, 7 * depth),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.65),
          blurRadius: 8 * depth,
          offset: Offset(-2 * depth, -2 * depth),
        ),
      ],
    );
  }

  /// Puffy soft pastel icon container used in KPI cards, quick actions & lists.
  static BoxDecoration iconWell({
    required Color accentColor,
    double radius = 14,
  }) {
    final softBg = Color.lerp(Colors.white, accentColor, 0.14) ?? accentColor;
    final topBg = Color.lerp(Colors.white, accentColor, 0.06) ?? Colors.white;

    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topBg, softBg],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.9),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: accentColor.withValues(alpha: 0.18),
          blurRadius: 10,
          offset: const Offset(2, 5),
        ),
        const BoxShadow(
          color: Color(0xD9FFFFFF),
          blurRadius: 6,
          offset: Offset(-2, -2),
        ),
      ],
    );
  }

  /// Softly recessed clay surface for text fields and nested wells.
  static BoxDecoration recessed({
    Color color = AppColors.surfaceMuted,
    double radius = AppSpacing.radiusMd,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppColors.clayRim,
        width: 1.2,
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x140B2A4A),
          blurRadius: 8,
          spreadRadius: -3,
          offset: Offset(2, 3),
        ),
        BoxShadow(
          color: Color(0xCCFFFFFF),
          blurRadius: 6,
          offset: Offset(-2, -2),
        ),
      ],
    );
  }

  /// Dark navy clay surface used for the administrator sidebar and hero blocks.
  static BoxDecoration darkSurface({
    double radius = AppSpacing.radiusLg,
    double depth = 1.0,
  }) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF143C66),
          AppColors.primary,
          AppColors.primaryDark,
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppColors.clayDarkRim,
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.clayDarkShadow.withValues(alpha: 0.28 * depth),
          blurRadius: 24 * depth,
          spreadRadius: -2,
          offset: Offset(4 * depth, 10 * depth),
        ),
      ],
    );
  }
}

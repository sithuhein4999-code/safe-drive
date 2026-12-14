import 'package:material_ui/material_ui.dart';

/// Central Safe Drive colour tokens.
///
/// The palette is deliberately shared between mobile and admin so both
/// experiences feel like one product.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF0B2A4A);
  static const Color primaryDark = Color(0xFF071D35);
  static const Color primaryLight = Color(0xFF174A7C);
  static const Color secondary = Color(0xFF38BDF8);
  static const Color secondaryDark = Color(0xFF0284C7);
  static const Color secondarySoft = Color(0xFFE2F5FD);

  // Surfaces (soft cool clay canvas & porcelain surfaces)
  static const Color background = Color(0xFFEAF0F8);
  static const Color surface = Color(0xFFF9FBFF);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEFF4FB);
  static const Color border = Color(0xFFDCE5F2);

  // Claymorphism shadows & highlights
  static const Color clayShadow = Color(0x220B2A4A);
  static const Color clayShadowSoft = Color(0x160B2A4A);
  static const Color clayHighlight = Color(0xF2FFFFFF);
  static const Color clayRim = Color(0xE6FFFFFF);
  static const Color clayDarkRim = Color(0x29FFFFFF);
  static const Color clayDarkShadow = Color(0x4504101F);

  // Text
  static const Color textPrimary = Color(0xFF13263B);
  static const Color textSecondary = Color(0xFF617287);
  static const Color textMuted = Color(0xFF8A98A8);

  // Semantic
  static const Color success = Color(0xFF1B9C6C);
  static const Color successSoft = Color(0xFFE7F7F0);
  static const Color warning = Color(0xFFE29A1A);
  static const Color warningSoft = Color(0xFFFFF5E2);
  static const Color danger = Color(0xFFE0454C);
  static const Color dangerSoft = Color(0xFFFDECEE);
  static const Color info = Color(0xFF2F7DE1);
  static const Color infoSoft = Color(0xFFEAF2FE);

  // Dashboard accents
  static const Color purple = Color(0xFF7C6CF6);
  static const Color teal = Color(0xFF17A6A0);
  static const Color slate = Color(0xFF5B6B7E);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryLight],
  );

  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondaryDark, secondary],
  );
}

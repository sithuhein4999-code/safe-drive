import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/clay_style.dart';

enum BannerTone { info, success, warning, danger, neutral }

/// Contextual banner for preview notices, API status and safety guidance.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = BannerTone.info,
    this.icon,
  });

  final String message;
  final String? title;
  final BannerTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(tone);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ClayStyle.surface(
        color: colors.background,
        radius: 18,
        borderColor: Colors.white.withValues(alpha: 0.85),
        depth: 0.65,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: ClayStyle.iconWell(
              accentColor: colors.foreground,
              radius: 12,
            ),
            child: Icon(
              icon ?? _iconFor(tone),
              color: colors.foreground,
              size: 17,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      color: colors.foreground,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: colors.foreground.withValues(alpha: 0.9),
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(BannerTone tone) {
    return switch (tone) {
      BannerTone.info => Icons.info_outline_rounded,
      BannerTone.success => Icons.check_circle_outline_rounded,
      BannerTone.warning => Icons.warning_amber_rounded,
      BannerTone.danger => Icons.error_outline_rounded,
      BannerTone.neutral => Icons.notes_rounded,
    };
  }

  _BannerColors _colorsFor(BannerTone tone) {
    return switch (tone) {
      BannerTone.info => const _BannerColors(
          background: AppColors.infoSoft,
          iconBackground: Color(0xFFDCEAFD),
          border: Color(0xFFCFE0F8),
          foreground: AppColors.info,
        ),
      BannerTone.success => const _BannerColors(
          background: AppColors.successSoft,
          iconBackground: Color(0xFFD8F2E7),
          border: Color(0xFFC7EADB),
          foreground: AppColors.success,
        ),
      BannerTone.warning => const _BannerColors(
          background: AppColors.warningSoft,
          iconBackground: Color(0xFFFCEBC9),
          border: Color(0xFFF5E0B5),
          foreground: AppColors.warning,
        ),
      BannerTone.danger => const _BannerColors(
          background: AppColors.dangerSoft,
          iconBackground: Color(0xFFFAD9DD),
          border: Color(0xFFF4C9CE),
          foreground: AppColors.danger,
        ),
      BannerTone.neutral => const _BannerColors(
          background: AppColors.surfaceMuted,
          iconBackground: AppColors.border,
          border: AppColors.border,
          foreground: AppColors.textSecondary,
        ),
    };
  }
}

class _BannerColors {
  const _BannerColors({
    required this.background,
    required this.iconBackground,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color iconBackground;
  final Color border;
  final Color foreground;
}

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';

/// Safe Drive brand mark shared by authentication, mobile and admin layouts.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 42,
    this.showWordmark = true,
    this.light = false,
    this.subtitle,
  });

  final double size;
  final bool showWordmark;
  final bool light;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D5A96),
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: Colors.white.withValues(alpha: light ? 0.28 : 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: light ? 0.38 : 0.28),
            blurRadius: 18,
            offset: const Offset(3, 8),
          ),
          if (!light)
            const BoxShadow(
              color: Color(0xE6FFFFFF),
              blurRadius: 10,
              offset: Offset(-3, -3),
            ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: size * 0.52,
          ),
          Positioned(
            bottom: size * 0.21,
            child: Container(
              width: size * 0.3,
              height: size * 0.045,
              decoration: BoxDecoration(
                color: AppColors.secondary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );

    if (!showWordmark) {
      return Semantics(label: AppConstants.appName, child: mark);
    }

    final titleColor = light ? Colors.white : AppColors.textPrimary;
    final subtitleColor =
        light ? Colors.white.withValues(alpha: 0.66) : AppColors.textSecondary;

    return Semantics(
      label: AppConstants.appName,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: 12),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: size * 0.43,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  height: 1.05,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: subtitleColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

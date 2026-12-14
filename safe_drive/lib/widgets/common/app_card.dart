import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';

/// Soft 3D claymorphic surface used throughout both mobile and admin screens.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.color = AppColors.surface,
    this.borderColor,
    this.radius = AppSpacing.radiusLg,
    this.elevation = 0,
    this.depth = 1.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color? borderColor;
  final double radius;
  final double elevation;
  final double depth;

  @override
  Widget build(BuildContext context) {
    final effectiveDepth = elevation > 0 ? depth * 1.15 : depth;
    final content = Padding(padding: padding, child: child);
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: ClayStyle.surface(
        color: color,
        radius: radius,
        borderColor: borderColor,
        depth: effectiveDepth,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                splashColor: AppColors.secondary.withValues(alpha: 0.14),
                highlightColor: AppColors.secondarySoft.withValues(alpha: 0.35),
                child: content,
              ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/core/constants/app_constants.dart';
import 'package:safe_drive/core/constants/clay_style.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger }

/// Brand-consistent claymorphic button used across both applications.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final foreground = _foregroundColor;
    final resolvedOnPressed = isLoading ? null : onPressed;
    final isDisabled = resolvedOnPressed == null;

    final loadingIndicator = SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: foreground,
      ),
    );

    final content = isLoading
        ? loadingIndicator
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          );

    if (variant == AppButtonVariant.ghost) {
      return SizedBox(
        width: isFullWidth ? double.infinity : null,
        child: TextButton(
          onPressed: resolvedOnPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryLight,
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
          ),
          child: content,
        ),
      );
    }

    final borderRadius = BorderRadius.circular(AppSpacing.radiusMd);
    final decoration = switch (variant) {
      AppButtonVariant.primary => ClayStyle.tinted(
          color: AppColors.primary,
          radius: AppSpacing.radiusMd,
          depth: isDisabled ? 0.35 : 0.9,
        ),
      AppButtonVariant.secondary => ClayStyle.surface(
          color: AppColors.secondarySoft,
          radius: AppSpacing.radiusMd,
          borderColor: Colors.white.withValues(alpha: 0.9),
          depth: isDisabled ? 0.35 : 0.75,
        ),
      AppButtonVariant.danger => ClayStyle.tinted(
          color: AppColors.danger,
          radius: AppSpacing.radiusMd,
          depth: isDisabled ? 0.35 : 0.9,
        ),
      AppButtonVariant.outline => ClayStyle.surface(
          color: AppColors.surface,
          radius: AppSpacing.radiusMd,
          borderColor: AppColors.clayRim,
          depth: isDisabled ? 0.3 : 0.65,
        ),
      AppButtonVariant.ghost => const BoxDecoration(),
    };

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: Opacity(
        opacity: isDisabled ? 0.55 : 1.0,
        child: DecoratedBox(
          decoration: decoration,
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: resolvedOnPressed,
              borderRadius: borderRadius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Center(widthFactor: isFullWidth ? null : 1, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color get _foregroundColor {
    return switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.danger => Colors.white,
      AppButtonVariant.secondary => AppColors.primary,
      AppButtonVariant.outline || AppButtonVariant.ghost => AppColors.primary,
    };
  }
}

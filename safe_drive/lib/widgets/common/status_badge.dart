import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';

enum StatusTone { neutral, info, success, warning, danger }

StatusTone accountStatusTone(AccountStatus status) {
  return switch (status) {
    AccountStatus.active => StatusTone.success,
    AccountStatus.pending => StatusTone.warning,
    AccountStatus.inactive => StatusTone.neutral,
    AccountStatus.suspended => StatusTone.danger,
    AccountStatus.rejected => StatusTone.danger,
  };
}

StatusTone vehicleStatusTone(VehicleStatus status) {
  return switch (status) {
    VehicleStatus.active => StatusTone.success,
    VehicleStatus.pending => StatusTone.warning,
    VehicleStatus.suspended => StatusTone.danger,
  };
}

StatusTone accidentSeverityTone(AccidentSeverity severity) {
  return switch (severity) {
    AccidentSeverity.minor => StatusTone.success,
    AccidentSeverity.moderate => StatusTone.warning,
    AccidentSeverity.major => StatusTone.danger,
    AccidentSeverity.fatal => StatusTone.danger,
  };
}

StatusTone accidentStatusTone(AccidentStatus status) {
  return switch (status) {
    AccidentStatus.reported => StatusTone.info,
    AccidentStatus.underReview => StatusTone.warning,
    AccidentStatus.resolved => StatusTone.success,
    AccidentStatus.closed => StatusTone.neutral,
  };
}

StatusTone hazardStatusTone(HazardStatus status) {
  return switch (status) {
    HazardStatus.pending => StatusTone.warning,
    HazardStatus.verified => StatusTone.info,
    HazardStatus.inProgress => StatusTone.warning,
    HazardStatus.resolved => StatusTone.success,
  };
}

StatusTone hazardSeverityTone(HazardSeverity severity) {
  return switch (severity) {
    HazardSeverity.low => StatusTone.info,
    HazardSeverity.medium => StatusTone.warning,
    HazardSeverity.high => StatusTone.danger,
  };
}

StatusTone notificationTypeTone(NotificationType type) {
  return switch (type) {
    NotificationType.emergency => StatusTone.danger,
    NotificationType.hazard => StatusTone.warning,
    NotificationType.accident => StatusTone.info,
    NotificationType.system => StatusTone.neutral,
  };
}

/// Compact status pill used in list items and data tables.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.showDot = true,
  });

  final String label;
  final StatusTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(colors.background, Colors.white, 0.45) ??
                colors.background,
            colors.background,
          ],
        ),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.foreground.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(1, 3),
          ),
          const BoxShadow(
            color: Color(0xCCFFFFFF),
            blurRadius: 4,
            offset: Offset(-1, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: colors.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.foreground,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  _BadgeColors _colorsFor(StatusTone tone) {
    return switch (tone) {
      StatusTone.neutral => const _BadgeColors(
          background: AppColors.surfaceMuted,
          foreground: AppColors.slate,
        ),
      StatusTone.info => const _BadgeColors(
          background: AppColors.infoSoft,
          foreground: AppColors.info,
        ),
      StatusTone.success => const _BadgeColors(
          background: AppColors.successSoft,
          foreground: AppColors.success,
        ),
      StatusTone.warning => const _BadgeColors(
          background: AppColors.warningSoft,
          foreground: AppColors.warning,
        ),
      StatusTone.danger => const _BadgeColors(
          background: AppColors.dangerSoft,
          foreground: AppColors.danger,
        ),
    };
  }
}

class _BadgeColors {
  const _BadgeColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

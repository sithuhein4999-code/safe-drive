import 'package:material_ui/material_ui.dart';
import 'package:safe_drive/core/constants/app_colors.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';

/// Presentation-only colour/icon mappings shared by mobile and admin.
abstract final class ModelStyle {
  static IconData hazardIcon(HazardType type) {
    return switch (type) {
      HazardType.pothole => Icons.warning_amber_rounded,
      HazardType.flooding => Icons.water_drop_outlined,
      HazardType.fallenTree => Icons.park_outlined,
      HazardType.roadwork => Icons.construction_outlined,
      HazardType.damagedSign => Icons.signpost_outlined,
      HazardType.poorLighting => Icons.lightbulb_outline_rounded,
      HazardType.other => Icons.report_problem_outlined,
    };
  }

  static Color hazardColor(HazardType type) {
    return switch (type) {
      HazardType.pothole => AppColors.warning,
      HazardType.flooding => AppColors.info,
      HazardType.fallenTree => AppColors.success,
      HazardType.roadwork => AppColors.warning,
      HazardType.damagedSign => AppColors.purple,
      HazardType.poorLighting => AppColors.slate,
      HazardType.other => AppColors.danger,
    };
  }

  static Color hazardSeverityColor(HazardSeverity severity) {
    return switch (severity) {
      HazardSeverity.low => AppColors.info,
      HazardSeverity.medium => AppColors.warning,
      HazardSeverity.high => AppColors.danger,
    };
  }

  static Color accidentSeverityColor(AccidentSeverity severity) {
    return switch (severity) {
      AccidentSeverity.minor => AppColors.success,
      AccidentSeverity.moderate => AppColors.warning,
      AccidentSeverity.major => AppColors.danger,
      AccidentSeverity.fatal => AppColors.primaryDark,
    };
  }

  static Color accidentStatusColor(AccidentStatus status) {
    return switch (status) {
      AccidentStatus.reported => AppColors.info,
      AccidentStatus.underReview => AppColors.warning,
      AccidentStatus.resolved => AppColors.success,
      AccidentStatus.closed => AppColors.slate,
    };
  }

  static Color accountStatusColor(AccountStatus status) {
    return switch (status) {
      AccountStatus.active => AppColors.success,
      AccountStatus.pending => AppColors.warning,
      AccountStatus.inactive => AppColors.slate,
      AccountStatus.suspended => AppColors.danger,
      AccountStatus.rejected => AppColors.danger,
    };
  }

  static Color vehicleStatusColor(VehicleStatus status) {
    return switch (status) {
      VehicleStatus.active => AppColors.success,
      VehicleStatus.pending => AppColors.warning,
      VehicleStatus.suspended => AppColors.danger,
    };
  }

  static Color vehicleTypeColor(VehicleType type) {
    return switch (type) {
      VehicleType.car => AppColors.info,
      VehicleType.motorcycle => AppColors.purple,
      VehicleType.truck => AppColors.warning,
      VehicleType.bus => AppColors.teal,
      VehicleType.taxi => AppColors.success,
      VehicleType.other => AppColors.slate,
    };
  }

  static IconData vehicleIcon(VehicleType type) {
    return switch (type) {
      VehicleType.car => Icons.directions_car_outlined,
      VehicleType.motorcycle => Icons.two_wheeler_outlined,
      VehicleType.truck => Icons.local_shipping_outlined,
      VehicleType.bus => Icons.directions_bus_outlined,
      VehicleType.taxi => Icons.local_taxi_outlined,
      VehicleType.other => Icons.commute_outlined,
    };
  }

  static Color roleColor(UserRole role) {
    return switch (role) {
      UserRole.driver => AppColors.info,
      UserRole.publicUser => AppColors.teal,
      UserRole.admin => AppColors.primary,
      UserRole.emergencyResponder => AppColors.warning,
    };
  }
}

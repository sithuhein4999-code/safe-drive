import 'package:safe_drive/core/localization/app_localizations.dart';

/// Categories used by the public hazard report flow.
enum HazardType {
  pothole,
  flooding,
  fallenTree,
  roadwork,
  damagedSign,
  poorLighting,
  other,
}

extension HazardTypeX on HazardType {
  String get label => switch (this) {
    HazardType.pothole => AppStrings.t('Pothole', 'လမ်းချိုင့်'),
    HazardType.flooding => AppStrings.t('Flooding', 'ရေဝပ်ခြင်း'),
    HazardType.fallenTree => AppStrings.t('Fallen tree', 'သစ်ပင်လဲ'),
    HazardType.roadwork => AppStrings.t('Roadwork', 'လမ်းပြင်ဆင်မှု'),
    HazardType.damagedSign => AppStrings.t('Damaged sign', 'ဆိုင်းဘုတ်ပျက်စီး'),
    HazardType.poorLighting => AppStrings.t('Poor lighting', 'လမ်းမီးမကောင်း'),
    HazardType.other => AppStrings.t('Other', 'အခြား'),
  };

  String get apiValue => switch (this) {
    HazardType.fallenTree => 'fallen_tree',
    HazardType.damagedSign => 'damaged_sign',
    HazardType.poorLighting => 'poor_lighting',
    _ => name,
  };
}

enum HazardStatus { pending, verified, inProgress, resolved }

extension HazardStatusX on HazardStatus {
  String get label => switch (this) {
    HazardStatus.pending => AppStrings.t('Pending', 'စောင့်ဆိုင်းနေ'),
    HazardStatus.verified => AppStrings.t('Verified', 'အတည်ပြုပြီး'),
    HazardStatus.inProgress => AppStrings.t('In progress', 'ဆောင်ရွက်နေ'),
    HazardStatus.resolved => AppStrings.t('Resolved', 'ဖြေရှင်းပြီး'),
  };

  String get apiValue => switch (this) {
    HazardStatus.inProgress => 'in_progress',
    _ => name,
  };
}

enum HazardSeverity { low, medium, high }

extension HazardSeverityX on HazardSeverity {
  String get label => switch (this) {
    HazardSeverity.low => AppStrings.t('Low', 'နည်း'),
    HazardSeverity.medium => AppStrings.t('Medium', 'အလယ်အလတ်'),
    HazardSeverity.high => AppStrings.t('High', 'မြင့်မား'),
  };

  String get apiValue => name;
}

/// Shared road hazard record for both apps.
class RoadHazardModel {
  const RoadHazardModel({
    required this.id,
    required this.type,
    required this.location,
    required this.reportedAt,
    required this.status,
    required this.severity,
    this.description = '',
    this.reportedBy = '',
    this.latitude,
    this.longitude,
  });

  final String id;
  final HazardType type;
  final String location;
  final DateTime reportedAt;
  final HazardStatus status;
  final HazardSeverity severity;
  final String description;
  final String reportedBy;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  factory RoadHazardModel.fromJson(Map<String, dynamic> json) {
    return RoadHazardModel(
      id: json['id']?.toString() ?? '',
      type: parseType(json['type']?.toString()),
      location: (json['location'] ?? '').toString(),
      reportedAt:
          _parseDate(json['reportedAt'] ?? json['reported_at']) ??
          DateTime.now(),
      status: parseStatus(json['status']?.toString()),
      severity: parseSeverity(json['severity']?.toString()),
      description: (json['description'] ?? '').toString(),
      reportedBy: (json['reportedBy'] ?? json['reported_by'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.apiValue,
      'location': location,
      'reportedAt': reportedAt.toIso8601String(),
      'status': status.apiValue,
      'severity': severity.apiValue,
      'description': description,
      'reportedBy': reportedBy,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  RoadHazardModel copyWith({
    String? id,
    HazardType? type,
    String? location,
    DateTime? reportedAt,
    HazardStatus? status,
    HazardSeverity? severity,
    String? description,
    String? reportedBy,
    double? latitude,
    double? longitude,
  }) {
    return RoadHazardModel(
      id: id ?? this.id,
      type: type ?? this.type,
      location: location ?? this.location,
      reportedAt: reportedAt ?? this.reportedAt,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      reportedBy: reportedBy ?? this.reportedBy,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  static HazardType parseType(String? value) {
    return switch (value?.toLowerCase().replaceAll(' ', '_')) {
      'flooding' || 'flood' => HazardType.flooding,
      'fallen_tree' || 'tree' => HazardType.fallenTree,
      'roadwork' || 'construction' => HazardType.roadwork,
      'damaged_sign' || 'sign' => HazardType.damagedSign,
      'poor_lighting' || 'lighting' => HazardType.poorLighting,
      'other' => HazardType.other,
      _ => HazardType.pothole,
    };
  }

  static HazardStatus parseStatus(String? value) {
    return switch (value?.toLowerCase().replaceAll(' ', '_')) {
      'verified' => HazardStatus.verified,
      'in_progress' || 'inprogress' => HazardStatus.inProgress,
      'resolved' || 'fixed' => HazardStatus.resolved,
      _ => HazardStatus.pending,
    };
  }

  static HazardSeverity parseSeverity(String? value) {
    return switch (value?.toLowerCase()) {
      'high' => HazardSeverity.high,
      'low' => HazardSeverity.low,
      _ => HazardSeverity.medium,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }
}

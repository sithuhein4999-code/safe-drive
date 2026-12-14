import 'package:safe_drive/core/localization/app_localizations.dart';

/// Severity assigned by the reporting workflow or reviewing administrator.
enum AccidentSeverity { minor, moderate, major, fatal }

extension AccidentSeverityX on AccidentSeverity {
  String get label => switch (this) {
    AccidentSeverity.minor => AppStrings.t('Minor', 'အသေးစား'),
    AccidentSeverity.moderate => AppStrings.t('Moderate', 'အလတ်စား'),
    AccidentSeverity.major => AppStrings.t('Major', 'ပြင်းထန်'),
    AccidentSeverity.fatal => AppStrings.t('Fatal', 'အသက်အန္တရာယ်ရှိ'),
  };

  String get apiValue => name;
}

enum AccidentStatus { reported, underReview, resolved, closed }

extension AccidentStatusX on AccidentStatus {
  String get label => switch (this) {
    AccidentStatus.reported => AppStrings.t('Reported', 'တင်ပြထား'),
    AccidentStatus.underReview => AppStrings.t('Under review', 'စစ်ဆေးနေ'),
    AccidentStatus.resolved => AppStrings.t('Resolved', 'ဖြေရှင်းပြီး'),
    AccidentStatus.closed => AppStrings.t('Closed', 'ပိတ်သိမ်းပြီး'),
  };

  String get apiValue => switch (this) {
    AccidentStatus.underReview => 'under_review',
    _ => name,
  };
}

/// Shared accident record.
///
/// Latitude/longitude are nullable by design: location capture is not enabled
/// in this preview, but the schema is ready for the future mobile client.
class AccidentModel {
  const AccidentModel({
    required this.id,
    required this.occurredAt,
    required this.location,
    required this.severity,
    required this.status,
    this.description = '',
    this.reporterId = '',
    this.reporterName = '',
    this.latitude,
    this.longitude,
    this.injuries = 0,
    this.vehiclesInvolved = 1,
    this.createdAt,
  });

  final String id;
  final DateTime occurredAt;
  final String location;
  final AccidentSeverity severity;
  final AccidentStatus status;
  final String description;
  final String reporterId;
  final String reporterName;
  final double? latitude;
  final double? longitude;
  final int injuries;
  final int vehiclesInvolved;
  final DateTime? createdAt;

  bool get hasCoordinates => latitude != null && longitude != null;

  factory AccidentModel.fromJson(Map<String, dynamic> json) {
    return AccidentModel(
      id: json['id']?.toString() ?? '',
      occurredAt: _parseDate(
            json['occurredAt'] ?? json['occurred_at'] ?? json['date'],
          ) ??
          DateTime.now(),
      location: (json['location'] ?? json['locationDescription'] ?? '')
          .toString(),
      severity: parseSeverity(json['severity']?.toString()),
      status: parseStatus(json['status']?.toString()),
      description: (json['description'] ?? '').toString(),
      reporterId: (json['reporterId'] ?? json['reporter_id'] ?? '').toString(),
      reporterName:
          (json['reporterName'] ?? json['reporter_name'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      injuries: (json['injuries'] as num?)?.toInt() ?? 0,
      vehiclesInvolved:
          (json['vehiclesInvolved'] as num?)?.toInt() ??
          (json['vehicles_involved'] as num?)?.toInt() ??
          1,
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'occurredAt': occurredAt.toIso8601String(),
      'location': location,
      'severity': severity.apiValue,
      'status': status.apiValue,
      'description': description,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'latitude': latitude,
      'longitude': longitude,
      'injuries': injuries,
      'vehiclesInvolved': vehiclesInvolved,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  AccidentModel copyWith({
    String? id,
    DateTime? occurredAt,
    String? location,
    AccidentSeverity? severity,
    AccidentStatus? status,
    String? description,
    String? reporterId,
    String? reporterName,
    double? latitude,
    double? longitude,
    int? injuries,
    int? vehiclesInvolved,
    DateTime? createdAt,
  }) {
    return AccidentModel(
      id: id ?? this.id,
      occurredAt: occurredAt ?? this.occurredAt,
      location: location ?? this.location,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      description: description ?? this.description,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      injuries: injuries ?? this.injuries,
      vehiclesInvolved: vehiclesInvolved ?? this.vehiclesInvolved,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static AccidentSeverity parseSeverity(String? value) {
    return switch (value?.toLowerCase()) {
      'moderate' || 'medium' => AccidentSeverity.moderate,
      'major' || 'high' => AccidentSeverity.major,
      'fatal' => AccidentSeverity.fatal,
      _ => AccidentSeverity.minor,
    };
  }

  static AccidentStatus parseStatus(String? value) {
    return switch (value?.toLowerCase().replaceAll(' ', '_')) {
      'under_review' || 'investigating' => AccidentStatus.underReview,
      'resolved' => AccidentStatus.resolved,
      'closed' => AccidentStatus.closed,
      _ => AccidentStatus.reported,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }
}

import 'package:safe_drive/core/localization/app_localizations.dart';

/// Vehicle classes recognised by the Taungoo pilot.
enum VehicleType { car, motorcycle, truck, bus, taxi, other }

extension VehicleTypeX on VehicleType {
  String get label => switch (this) {
    VehicleType.car => AppStrings.t('Car', 'ကား'),
    VehicleType.motorcycle => AppStrings.t('Motorcycle', 'ဆိုင်ကယ်'),
    VehicleType.truck => AppStrings.t('Truck', 'ကုန်တင်ကား'),
    VehicleType.bus => AppStrings.t('Bus', 'ဘတ်စ်ကား'),
    VehicleType.taxi => AppStrings.t('Taxi', 'တက္ကစီ'),
    VehicleType.other => AppStrings.t('Other', 'အခြား'),
  };

  String get apiValue => name;
}

enum VehicleStatus { active, pending, suspended }

extension VehicleStatusX on VehicleStatus {
  String get label => switch (this) {
    VehicleStatus.active => AppStrings.t('Active', 'အတည်ပြုပြီး'),
    VehicleStatus.pending => AppStrings.t('Pending', 'စောင့်ဆိုင်းနေ'),
    VehicleStatus.suspended => AppStrings.t('Suspended', 'ယာယီပိတ်ထား'),
  };

  String get apiValue => name;
}

/// Shared vehicle model used by driver profiles and admin management.
class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.ownerId,
    required this.registrationNumber,
    required this.make,
    required this.model,
    required this.year,
    this.ownerName = '',
    this.type = VehicleType.car,
    this.color = '',
    this.status = VehicleStatus.pending,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String registrationNumber;
  final String make;
  final String model;
  final int year;
  final VehicleType type;
  final String color;
  final VehicleStatus status;
  final DateTime? createdAt;

  String get displayName => '$make $model'.trim();

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id']?.toString() ?? '',
      ownerId: (json['ownerId'] ?? json['owner_id'] ?? '').toString(),
      ownerName: (json['ownerName'] ?? json['owner_name'] ?? '').toString(),
      registrationNumber:
          (json['registrationNumber'] ??
                  json['registration_number'] ??
                  json['plateNumber'] ??
                  '')
              .toString(),
      make: (json['make'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      year: (json['year'] as num?)?.toInt() ?? 0,
      type: parseType(json['type']?.toString()),
      color: (json['color'] ?? '').toString(),
      status: parseStatus(json['status']?.toString()),
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'registrationNumber': registrationNumber,
      'make': make,
      'model': model,
      'year': year,
      'type': type.apiValue,
      'color': color,
      'status': status.apiValue,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  VehicleModel copyWith({
    String? id,
    String? ownerId,
    String? ownerName,
    String? registrationNumber,
    String? make,
    String? model,
    int? year,
    VehicleType? type,
    String? color,
    VehicleStatus? status,
    DateTime? createdAt,
  }) {
    return VehicleModel(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      type: type ?? this.type,
      color: color ?? this.color,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static VehicleType parseType(String? value) {
    return switch (value?.toLowerCase()) {
      'motorcycle' || 'bike' => VehicleType.motorcycle,
      'truck' => VehicleType.truck,
      'bus' => VehicleType.bus,
      'taxi' => VehicleType.taxi,
      'other' => VehicleType.other,
      _ => VehicleType.car,
    };
  }

  static VehicleStatus parseStatus(String? value) {
    return switch (value?.toLowerCase()) {
      'active' || 'approved' => VehicleStatus.active,
      'suspended' => VehicleStatus.suspended,
      _ => VehicleStatus.pending,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }
}

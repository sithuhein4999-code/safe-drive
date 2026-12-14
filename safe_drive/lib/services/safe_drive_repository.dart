import 'dart:typed_data';

import 'package:safe_drive/core/constants/api_constants.dart';
import 'package:safe_drive/core/constants/sample_data.dart';
import 'package:safe_drive/models/accident_model.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/models/road_hazard_model.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/models/vehicle_model.dart';
import 'package:safe_drive/services/api_service.dart';
import 'package:safe_drive/services/auth_service.dart';
import 'package:safe_drive/services/location_service.dart';

/// Aggregated administrator dashboard counts returned by `/api/reports/dashboard`.
class DashboardSummary {
  const DashboardSummary({
    required this.totalUsers,
    required this.registeredDrivers,
    required this.registeredVehicles,
    required this.totalAccidents,
    required this.activeHazards,
  });

  final int totalUsers;
  final int registeredDrivers;
  final int registeredVehicles;
  final int totalAccidents;
  final int activeHazards;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      registeredDrivers: (json['registeredDrivers'] as num?)?.toInt() ?? 0,
      registeredVehicles: (json['registeredVehicles'] as num?)?.toInt() ?? 0,
      totalAccidents: (json['totalAccidents'] as num?)?.toInt() ?? 0,
      activeHazards: (json['activeHazards'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Driver trip record stored in `/api/trips`.
class DrivingTripRecord {
  const DrivingTripRecord({
    required this.id,
    required this.routeName,
    required this.distanceKm,
    required this.durationMinutes,
    required this.safetyNotes,
    required this.completedAt,
  });

  final String id;
  final String routeName;
  final double distanceKm;
  final int durationMinutes;
  final int safetyNotes;
  final DateTime completedAt;

  factory DrivingTripRecord.fromJson(Map<String, dynamic> json) {
    return DrivingTripRecord(
      id: json['id']?.toString() ?? '',
      routeName: json['routeName']?.toString() ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      safetyNotes: (json['safetyNotes'] as num?)?.toInt() ?? 0,
      completedAt:
          DateTime.tryParse(json['completedAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

/// Emergency contact entry stored in `/api/emergency-contacts`.
class EmergencyContactRecord {
  const EmergencyContactRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.phone,
    required this.description,
  });

  final String id;
  final String name;
  final String category;
  final String phone;
  final String description;

  factory EmergencyContactRecord.fromJson(Map<String, dynamic> json) {
    return EmergencyContactRecord(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Emergency',
      phone: json['phone']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

/// Real-time SOS emergency alert stored in `/api/sos`.
class SosAlertRecord {
  const SosAlertRecord({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userRole,
    required this.locationName,
    required this.status,
    required this.triggeredAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String userRole;
  final String locationName;
  final String status;
  final DateTime triggeredAt;

  factory SosAlertRecord.fromJson(Map<String, dynamic> json) {
    return SosAlertRecord(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? 'Safe Drive User',
      userPhone: json['userPhone']?.toString() ?? '',
      userRole: json['userRole']?.toString() ?? 'driver',
      locationName: json['locationName']?.toString() ?? 'Taungoo',
      status: json['status']?.toString() ?? 'active',
      triggeredAt:
          DateTime.tryParse(json['triggeredAt']?.toString() ?? '') ??
              DateTime.now(),
    );
  }
}

/// Shared repository connecting mobile and admin screens to `SafeDrive.Api`.
class SafeDriveRepository {
  SafeDriveRepository._() {
    api = ApiService();
    auth = AuthService(apiService: api);
    location = DeviceLocationService();
  }

  static final SafeDriveRepository instance = SafeDriveRepository._();

  late final ApiService api;
  late final AuthService auth;
  late final DeviceLocationService location;

  String? get _token => auth.accessToken;

  Future<List<RoadHazardModel>> fetchHazards() async {
    final data = await api.get(ApiConstants.roadHazards, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => RoadHazardModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<RoadHazardModel> submitHazard({
    required HazardType type,
    required String location,
    required HazardSeverity severity,
    required String description,
    double? latitude,
    double? longitude,
  }) async {
    final data = await api.post(
      ApiConstants.roadHazards,
      token: _token,
      body: {
        'type': type.apiValue,
        'location': location.trim(),
        'severity': severity.apiValue,
        'description': description.trim(),
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );
    return RoadHazardModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<AccidentModel> submitAccident({
    required DateTime occurredAt,
    required String location,
    required AccidentSeverity severity,
    required String description,
    required int injuries,
    required int vehiclesInvolved,
    double? latitude,
    double? longitude,
  }) async {
    final data = await api.post(
      ApiConstants.accidents,
      token: _token,
      body: {
        'occurredAt': occurredAt.toUtc().toIso8601String(),
        'location': location.trim(),
        'severity': severity.apiValue,
        'description': description.trim(),
        'injuries': injuries,
        'vehiclesInvolved': vehiclesInvolved,
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );
    return AccidentModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<NotificationModel>> fetchAnnouncements() async {
    final data = await api.get(ApiConstants.notifications, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<List<HospitalRecord>> fetchHospitals() async {
    final data = await api.get(ApiConstants.hospitals, token: _token);
    if (data is List) {
      return data.whereType<Map<dynamic, dynamic>>().map((raw) {
        final map = Map<String, dynamic>.from(raw);
        final rawServices = map['services'];
        final services = rawServices is List
            ? rawServices.map((e) => e.toString()).toList(growable: false)
            : const <String>[];
        return HospitalRecord(
          id: map['id']?.toString() ?? '',
          name: map['name']?.toString() ?? '',
          category: map['category']?.toString() ?? 'General',
          address: map['address']?.toString() ?? '',
          hours: map['hours']?.toString() ?? '',
          services: services,
          isEmergencyReady: map['isEmergencyReady'] == true,
          note: map['note']?.toString() ?? '',
        );
      }).toList(growable: false);
    }
    return const [];
  }

  Future<List<SafetyTipRecord>> fetchSafetyTips() async {
    final data = await api.get(ApiConstants.safetyTips, token: _token);
    if (data is List) {
      return data.whereType<Map<dynamic, dynamic>>().map((raw) {
        final map = Map<String, dynamic>.from(raw);
        final rawChecklist = map['checklist'];
        final checklist = rawChecklist is List
            ? rawChecklist.map((e) => e.toString()).toList(growable: false)
            : const <String>[];
        return SafetyTipRecord(
          id: map['id']?.toString() ?? '',
          title: map['title']?.toString() ?? '',
          category: map['category']?.toString() ?? 'City Driving',
          summary: map['summary']?.toString() ?? '',
          checklist: checklist,
        );
      }).toList(growable: false);
    }
    return const [];
  }

  Future<DashboardSummary> fetchDashboardSummary() async {
    final data = await api.get(ApiConstants.dashboardSummary, token: _token);
    return DashboardSummary.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<UserModel>> fetchUsers() async {
    final data = await api.get(ApiConstants.users, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<UserModel> createUser({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    String address = '',
    String licenseNumber = '',
  }) async {
    final data = await api.post(
      ApiConstants.users,
      token: _token,
      body: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'role': role.apiValue,
        'address': address.trim(),
        'licenseNumber': licenseNumber.trim(),
      },
    );
    return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<UserModel> updateUserStatus(String id, AccountStatus status) async {
    final data = await api.patch(
      '${ApiConstants.users}/$id/status',
      token: _token,
      body: {'status': status.apiValue},
    );
    return UserModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<VehicleModel>> fetchVehicles() async {
    final data = await api.get(ApiConstants.vehicles, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => VehicleModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<VehicleModel> createVehicle({
    required String registrationNumber,
    required String make,
    required String model,
    required int year,
    required VehicleType type,
    required String color,
    String? ownerId,
  }) async {
    final data = await api.post(
      ApiConstants.vehicles,
      token: _token,
      body: {
        'registrationNumber': registrationNumber.trim(),
        'make': make.trim(),
        'model': model.trim(),
        'year': year,
        'type': type.apiValue,
        'color': color.trim(),
        if (ownerId != null && ownerId.isNotEmpty) 'userId': ownerId,
      },
    );
    return VehicleModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<VehicleModel> updateVehicleStatus(
    String id,
    VehicleStatus status,
  ) async {
    final data = await api.patch(
      '${ApiConstants.vehicles}/$id/status',
      token: _token,
      body: {'status': status.apiValue},
    );
    return VehicleModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> deleteVehicle(String id) async {
    await api.delete('${ApiConstants.vehicles}/$id', token: _token);
  }

  Future<List<AccidentModel>> fetchAccidents() async {
    final data = await api.get(ApiConstants.accidents, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => AccidentModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<AccidentModel> updateAccidentStatus(
    String id,
    AccidentStatus status,
  ) async {
    final data = await api.patch(
      '${ApiConstants.accidents}/$id/status',
      token: _token,
      body: {'status': status.apiValue},
    );
    return AccidentModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<RoadHazardModel> updateHazardStatus(
    String id,
    HazardStatus status,
  ) async {
    final data = await api.patch(
      '${ApiConstants.roadHazards}/$id/status',
      token: _token,
      body: {'status': status.apiValue},
    );
    return RoadHazardModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<NotificationModel> broadcastNotification({
    required String title,
    required String message,
    required NotificationType type,
    required NotificationAudience audience,
  }) async {
    final data = await api.post(
      ApiConstants.notifications,
      token: _token,
      body: {
        'title': title.trim(),
        'message': message.trim(),
        'type': type.apiValue,
        'audience': audience.apiValue,
      },
    );
    return NotificationModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<UserModel> updateMyProfile({
    required String fullName,
    required String phone,
    required String address,
    required String licenseNumber,
  }) async {
    final data = await api.put(
      '${ApiConstants.users}/me',
      token: _token,
      body: {
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'licenseNumber': licenseNumber.trim(),
      },
    );
    final updated = UserModel.fromJson(Map<String, dynamic>.from(data as Map));
    auth.updateCurrentUser(updated);
    return updated;
  }

  Future<List<DrivingTripRecord>> fetchMyTrips() async {
    final data = await api.get(ApiConstants.trips, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => DrivingTripRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<DrivingTripRecord> logTrip({
    required String routeName,
    required double distanceKm,
    required int durationMinutes,
    int safetyNotes = 0,
  }) async {
    final data = await api.post(
      ApiConstants.trips,
      token: _token,
      body: {
        'routeName': routeName.trim(),
        'distanceKm': distanceKm,
        'durationMinutes': durationMinutes,
        'safetyNotes': safetyNotes,
      },
    );
    return DrivingTripRecord.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> markAnnouncementRead(String id) async {
    await api.patch('${ApiConstants.notifications}/$id/read', token: _token);
  }

  Future<List<EmergencyContactRecord>> fetchEmergencyContacts() async {
    final data = await api.get(ApiConstants.emergencyContacts, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (e) =>
                EmergencyContactRecord.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(growable: false);
    }
    return const [];
  }

  Future<String> uploadRegistrationPhoto({
    required Uint8List bytes,
    required String filename,
  }) async {
    final data = await api.uploadBytes(
      ApiConstants.uploadsRegistration,
      bytes: bytes,
      filename: filename,
    );
    if (data is Map && data['url'] is String) {
      return data['url'] as String;
    }
    return '';
  }

  Future<SosAlertRecord> triggerSos({
    required String locationName,
    double? latitude,
    double? longitude,
  }) async {
    final data = await api.post(
      ApiConstants.sos,
      token: _token,
      body: {
        'locationName': locationName,
        'latitude': ?latitude,
        'longitude': ?longitude,
      },
    );
    return SosAlertRecord.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<SosAlertRecord>> fetchAllSosAlerts() async {
    final data = await api.get(ApiConstants.sos, token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => SosAlertRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<List<SosAlertRecord>> fetchActiveSosAlerts() async {
    final data = await api.get('${ApiConstants.sos}/active', token: _token);
    if (data is List) {
      return data
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => SosAlertRecord.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    }
    return const [];
  }

  Future<void> acknowledgeSosAlert(String id) async {
    await api.patch('${ApiConstants.sos}/$id/acknowledge', token: _token);
  }
}

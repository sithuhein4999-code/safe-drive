import 'package:safe_drive/core/localization/app_localizations.dart';

/// Rider/driver account roles supported by Safe Drive.
enum UserRole { driver, publicUser, admin, emergencyResponder }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.driver => AppStrings.t('Driver', 'ယာဉ်မောင်း'),
    UserRole.publicUser => AppStrings.t('Public user', 'အများပြည်သူ'),
    UserRole.admin => AppStrings.t('Administrator', 'စီမံခန့်ခွဲသူ'),
    UserRole.emergencyResponder =>
      AppStrings.t('Emergency responder', 'အရေးပေါ်ကယ်ဆယ်ရေး'),
  };

  String get apiValue => switch (this) {
    UserRole.driver => 'driver',
    UserRole.publicUser => 'public_user',
    UserRole.admin => 'admin',
    UserRole.emergencyResponder => 'emergency_responder',
  };
}

/// Account state controlled by the administrator dashboard.
enum AccountStatus { active, pending, inactive, suspended, rejected }

extension AccountStatusX on AccountStatus {
  String get label => switch (this) {
    AccountStatus.active => AppStrings.t('Active', 'အသုံးပြုနေ'),
    AccountStatus.pending => AppStrings.t('Pending', 'စောင့်ဆိုင်းနေ'),
    AccountStatus.inactive => AppStrings.t('Inactive', 'မသုံးတော့ပါ'),
    AccountStatus.suspended => AppStrings.t('Suspended', 'ယာယီပိတ်ထား'),
    AccountStatus.rejected => AppStrings.t('Rejected', 'ငြင်းပယ်ထား'),
  };

  String get apiValue => name;
}

/// Shared representation of a Safe Drive account.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.role = UserRole.driver,
    this.status = AccountStatus.active,
    this.address = '',
    this.licenseNumber = '',
    this.driverLicenseImageUrl = '',
    this.driverLicenseBackImageUrl = '',
    this.createdAt,
    this.isVerified = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final AccountStatus status;
  final String address;
  final String licenseNumber;
  final String driverLicenseImageUrl;
  final String driverLicenseBackImageUrl;
  final DateTime? createdAt;
  final bool isVerified;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      fullName:
          (json['fullName'] ?? json['full_name'] ?? json['name'] ?? '')
              .toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: parseRole(json['role']?.toString()),
      status: parseStatus(json['status']?.toString()),
      address: (json['address'] ?? '').toString(),
      licenseNumber:
          (json['licenseNumber'] ?? json['license_number'] ?? '').toString(),
      driverLicenseImageUrl:
          (json['driverLicenseImageUrl'] ?? '').toString(),
      driverLicenseBackImageUrl:
          (json['driverLicenseBackImageUrl'] ?? '').toString(),
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
      isVerified: json['isVerified'] == true || json['is_verified'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'role': role.apiValue,
      'status': status.apiValue,
      'address': address,
      'licenseNumber': licenseNumber,
      'createdAt': createdAt?.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    AccountStatus? status,
    String? address,
    String? licenseNumber,
    DateTime? createdAt,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      address: address ?? this.address,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  static UserRole parseRole(String? value) {
    return switch (value?.toLowerCase().replaceAll(' ', '_')) {
      'admin' || 'administrator' => UserRole.admin,
      'emergency_responder' || 'responder' =>
        UserRole.emergencyResponder,
      'public_user' || 'publicuser' || 'public' => UserRole.publicUser,
      _ => UserRole.driver,
    };
  }

  static AccountStatus parseStatus(String? value) {
    return switch (value?.toLowerCase()) {
      'pending' => AccountStatus.pending,
      'inactive' => AccountStatus.inactive,
      'suspended' => AccountStatus.suspended,
      'rejected' => AccountStatus.rejected,
      _ => AccountStatus.active,
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }
}

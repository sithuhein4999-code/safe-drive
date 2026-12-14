import 'package:safe_drive/core/constants/api_constants.dart';
import 'package:safe_drive/core/exceptions/api_exception.dart';
import 'package:safe_drive/models/user_model.dart';
import 'package:safe_drive/services/api_service.dart';

/// Result returned by a successful ASP.NET Core authentication request.
class AuthResult {
  const AuthResult({
    required this.user,
    required this.accessToken,
    this.refreshToken,
    this.pendingApproval = false,
    this.message,
  });

  final UserModel user;
  final String accessToken;
  final String? refreshToken;
  final bool pendingApproval;
  final String? message;
}

/// Handles authentication state against the future ASP.NET Core Web API.
///
/// No session is written to disk in this preview. Production should persist it
/// with a secure storage plugin (for example flutter_secure_storage), never
/// with Firebase. In-memory state is intentional until the API contract exists.
class AuthService {
  AuthService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  String? _accessToken;
  String? _refreshToken;
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  String? get accessToken => _accessToken;
  bool get isAuthenticated =>
      _accessToken != null && _accessToken!.isNotEmpty;

  void updateCurrentUser(UserModel user) {
    _currentUser = user;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      ApiConstants.login,
      body: {'email': email.trim(), 'password': password},
    );
    return _consumeAuthResponse(response);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    UserRole role = UserRole.driver,
    String? address,
    String? licenseNumber,
    String? emergencyContact,
    String? driverLicenseImageUrl,
    String? driverLicenseBackImageUrl,
    String? vehicleNumber,
    String? vehicleLicenseNumber,
    String? vehicleLicenseImageUrl,
    String? vehicleLicenseBackImageUrl,
    String? vehicleType,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColor,
  }) async {
    final response = await _apiService.post(
      ApiConstants.register,
      body: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'role': role.apiValue,
        if (address != null && address.trim().isNotEmpty)
          'address': address.trim(),
        if (licenseNumber != null && licenseNumber.trim().isNotEmpty)
          'licenseNumber': licenseNumber.trim(),
        if (emergencyContact != null && emergencyContact.trim().isNotEmpty)
          'emergencyContact': emergencyContact.trim(),
        if (driverLicenseImageUrl != null &&
            driverLicenseImageUrl.trim().isNotEmpty)
          'driverLicenseImageUrl': driverLicenseImageUrl.trim(),
        if (driverLicenseBackImageUrl != null &&
            driverLicenseBackImageUrl.trim().isNotEmpty)
          'driverLicenseBackImageUrl': driverLicenseBackImageUrl.trim(),
        if (vehicleNumber != null && vehicleNumber.trim().isNotEmpty)
          'vehicleNumber': vehicleNumber.trim(),
        if (vehicleLicenseNumber != null &&
            vehicleLicenseNumber.trim().isNotEmpty)
          'vehicleLicenseNumber': vehicleLicenseNumber.trim(),
        if (vehicleLicenseImageUrl != null &&
            vehicleLicenseImageUrl.trim().isNotEmpty)
          'vehicleLicenseImageUrl': vehicleLicenseImageUrl.trim(),
        if (vehicleLicenseBackImageUrl != null &&
            vehicleLicenseBackImageUrl.trim().isNotEmpty)
          'vehicleLicenseBackImageUrl': vehicleLicenseBackImageUrl.trim(),
        if (vehicleType != null && vehicleType.trim().isNotEmpty)
          'vehicleType': vehicleType.trim(),
        if (vehicleMake != null && vehicleMake.trim().isNotEmpty)
          'vehicleMake': vehicleMake.trim(),
        if (vehicleModel != null && vehicleModel.trim().isNotEmpty)
          'vehicleModel': vehicleModel.trim(),
        if (vehicleColor != null && vehicleColor.trim().isNotEmpty)
          'vehicleColor': vehicleColor.trim(),
      },
    );
    return _consumeAuthResponse(response);
  }

  /// Clears local authentication state.
  ///
  /// Token revocation is deliberately left to the backend contract.
  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
  }

  AuthResult _consumeAuthResponse(dynamic response) {
    final map = _asMap(response, 'authentication response');
    final payload = _unwrapPayload(map);
    final pendingApproval = payload['pendingApproval'] == true;
    final userJson = payload['user'] ?? payload['account'];
    if (userJson is! Map) {
      throw const ApiException(
        'The authentication response did not include a user profile.',
      );
    }

    final user = UserModel.fromJson(Map<String, dynamic>.from(userJson));

    if (pendingApproval) {
      return AuthResult(
        user: user,
        accessToken: '',
        pendingApproval: true,
        message: payload['message']?.toString(),
      );
    }

    final token = _readString(payload, const [
      'accessToken',
      'access_token',
      'token',
    ]);

    if (token == null || token.isEmpty) {
      throw const ApiException(
        'The authentication response did not include an access token.',
      );
    }

    _accessToken = token;
    _refreshToken =
        _readString(payload, const ['refreshToken', 'refresh_token']);
    _currentUser = user;

    return AuthResult(
      user: user,
      accessToken: token,
      refreshToken: _refreshToken,
    );
  }

  static Map<String, dynamic> _asMap(dynamic value, String label) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    throw ApiException('Unexpected $label format.');
  }

  static Map<String, dynamic> _unwrapPayload(Map<String, dynamic> map) {
    final data = map['data'];
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return map;
  }

  static String? _readString(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value is String && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }
}

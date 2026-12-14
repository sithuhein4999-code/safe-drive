import 'package:safe_drive/core/constants/api_constants.dart';
import 'package:safe_drive/core/exceptions/api_exception.dart';
import 'package:safe_drive/models/notification_model.dart';
import 'package:safe_drive/services/api_service.dart';

/// Notification API client.
///
/// Push notifications (FCM/APNs) are not part of this build. The client is
/// transport-agnostic: a future release can register a device token here and
/// receive notifications from the ASP.NET Core backend, while MySQL remains the
/// system of record.
class NotificationService {
  NotificationService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<NotificationModel>> fetchNotifications({
    required String token,
    bool unreadOnly = false,
  }) async {
    final response = await _apiService.get(
      ApiConstants.notifications,
      queryParameters: {
        'unreadOnly': unreadOnly.toString(),
      },
      token: token,
    );
    return _extractList(response)
        .map(
          (item) => NotificationModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList(growable: false);
  }

  Future<NotificationModel> createNotification({
    required String token,
    required String title,
    required String message,
    required NotificationType type,
    required NotificationAudience audience,
  }) async {
    final response = await _apiService.post(
      ApiConstants.notifications,
      token: token,
      body: {
        'title': title.trim(),
        'message': message.trim(),
        'type': type.apiValue,
        'audience': audience.apiValue,
      },
    );
    if (response is Map) {
      return NotificationModel.fromJson(
        Map<String, dynamic>.from(response),
      );
    }
    throw const ApiException('Unexpected notification response format.');
  }

  Future<void> markAsRead({
    required String token,
    required String notificationId,
  }) async {
    await _apiService.put(
      '${ApiConstants.notifications}/$notificationId/read',
      token: token,
    );
  }

  /// Placeholder for the future push-token registration handshake.
  Future<void> registerDeviceToken({
    required String token,
    required String deviceToken,
    required String platform,
  }) async {
    await _apiService.post(
      '${ApiConstants.notifications}/devices',
      token: token,
      body: {'deviceToken': deviceToken, 'platform': platform},
    );
  }

  List<dynamic> _extractList(dynamic response) {
    if (response is List) {
      return response;
    }
    if (response is Map) {
      for (final key in ['items', 'data', 'results']) {
        final value = response[key];
        if (value is List) {
          return value;
        }
      }
    }
    throw const ApiException('Unexpected notifications response format.');
  }
}

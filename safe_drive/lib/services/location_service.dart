import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:safe_drive/core/localization/app_localizations.dart';

/// A single location reading with resolved place name, accuracy and speed.
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    this.addressName,
    this.accuracyMeters,
    this.speedMetersPerSecond,
    this.headingDegrees,
  });

  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final String? addressName;
  final double? accuracyMeters;
  final double? speedMetersPerSecond;
  final double? headingDegrees;

  /// Speed converted from m/s to km/h (clamped to >= 0).
  double get speedKph {
    final mps = speedMetersPerSecond ?? 0;
    return mps <= 0 ? 0 : mps * 3.6;
  }

  /// True when the reading came from coarse Wi-Fi / IP estimation (>100 m).
  bool get isApproximate => (accuracyMeters ?? 0) > 100;

  /// Human-readable place name (never exposes raw lat/lng numbers in UI).
  String get displayLocation {
    final name = addressName?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return 'Current device location';
  }

  /// Haversine distance in kilometres from this fix to a target point.
  double distanceKmTo(double targetLat, double targetLng) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(targetLat - latitude);
    final dLng = _toRad(targetLng - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(latitude)) *
            math.cos(_toRad(targetLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRad(double deg) => deg * (math.pi / 180.0);
}

/// Contract for device location and speed integration.
abstract interface class LocationService {
  bool get isAvailable;

  /// Requests OS/browser permission. Returns `true` only when usable.
  Future<bool> requestPermission();

  /// Returns `null` when location is unavailable or permission is denied.
  Future<LocationFix?> currentFix();

  /// Continuous fixes for the live speed monitor.
  Stream<LocationFix> fixes();

  Future<void> dispose();
}

/// Live GPS + Reverse Geocoding service backed by `geolocator` + OSM Nominatim.
class DeviceLocationService implements LocationService {
  DeviceLocationService();

  LocationFix? _lastFix;
  String? _cachedAddress;
  double? _cachedLat;
  double? _cachedLng;

  LocationFix? get lastFix => _lastFix;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> requestPermission() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<LocationFix?> currentFix() async {
    try {
      final granted = await requestPermission();
      if (!granted) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final placeName = await _resolvePlaceName(
        position.latitude,
        position.longitude,
      );
      final fix = _fromPosition(position, addressName: placeName);
      _lastFix = fix;
      return fix;
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<LocationFix> fixes() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).asyncMap((position) async {
      final placeName = await _resolvePlaceName(
        position.latitude,
        position.longitude,
      );
      final fix = _fromPosition(position, addressName: placeName);
      _lastFix = fix;
      return fix;
    });
  }

  /// Sets a user-adjusted pin from the interactive map and resolves its name.
  Future<LocationFix> setManualLocation(double lat, double lng) async {
    _cachedAddress = null;
    final placeName = await _resolvePlaceName(lat, lng);
    final fix = LocationFix(
      latitude: lat,
      longitude: lng,
      capturedAt: DateTime.now(),
      addressName: placeName,
      accuracyMeters: 5,
    );
    _lastFix = fix;
    return fix;
  }

  Future<String> _resolvePlaceName(double lat, double lng) async {
    // Reuse cached name if moved less than ~80m to avoid excessive requests
    if (_cachedAddress != null &&
        _cachedLat != null &&
        _cachedLng != null &&
        (lat - _cachedLat!).abs() < 0.0008 &&
        (lng - _cachedLng!).abs() < 0.0008) {
      return _cachedAddress!;
    }

    try {
      final lang = AppStrings.isMyanmar ? 'my,en' : 'en';
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=jsonv2&lat=$lat&lon=$lng&zoom=18&addressdetails=1'
        '&accept-language=$lang',
      );
      final response = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final addr = decoded['address'];
          if (addr is Map<String, dynamic>) {
            final parts = <String>[];
            for (final key in [
              'road',
              'village',
              'hamlet',
              'neighbourhood',
              'suburb',
              'quarter',
              'town',
              'city',
              'state',
            ]) {
              final value = addr[key]?.toString().trim();
              if (value != null &&
                  value.isNotEmpty &&
                  !parts.contains(value)) {
                parts.add(value);
                if (parts.length >= 3) break;
              }
            }
            if (parts.isNotEmpty) {
              final resolved = parts.join(', ');
              _cachedAddress = resolved;
              _cachedLat = lat;
              _cachedLng = lng;
              return resolved;
            }
          }
          final display = decoded['display_name']?.toString().trim();
          if (display != null && display.isNotEmpty) {
            final shortName = display.split(',').take(3).join(', ').trim();
            _cachedAddress = shortName;
            _cachedLat = lat;
            _cachedLng = lng;
            return shortName;
          }
        }
      }
    } catch (_) {
      // Fall back gracefully if offline or blocked.
    }

    return _cachedAddress ?? 'Current device location';
  }

  static LocationFix _fromPosition(
    Position position, {
    String? addressName,
  }) {
    return LocationFix(
      latitude: position.latitude,
      longitude: position.longitude,
      capturedAt: position.timestamp,
      addressName: addressName,
      accuracyMeters: position.accuracy,
      speedMetersPerSecond: position.speed,
      headingDegrees: position.heading,
    );
  }

  @override
  Future<void> dispose() async {}
}

/// Safe stand-in useful for tests when no platform location plugin is active.
class UnavailableLocationService implements LocationService {
  const UnavailableLocationService();

  @override
  bool get isAvailable => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<LocationFix?> currentFix() async => null;

  @override
  Stream<LocationFix> fixes() => const Stream<LocationFix>.empty();

  @override
  Future<void> dispose() async {}
}

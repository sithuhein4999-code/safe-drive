import 'package:safe_drive/services/alarm_sound_stub.dart'
    if (dart.library.js_interop) 'package:safe_drive/services/alarm_sound_web.dart'
    as impl;

/// Plays or stops the emergency SOS siren on supported platforms (Flutter Web).
abstract final class AlarmSound {
  static void playEmergencySiren() => impl.playEmergencySiren();
  static void stopEmergencySiren() => impl.stopEmergencySiren();
}

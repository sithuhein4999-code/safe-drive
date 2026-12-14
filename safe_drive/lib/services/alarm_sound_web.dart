import 'dart:js_interop';

@JS('safeDrivePlayAlarm')
external void _safeDrivePlayAlarm();

@JS('safeDriveStopAlarm')
external void _safeDriveStopAlarm();

void playEmergencySiren() {
  try {
    _safeDrivePlayAlarm();
  } catch (_) {}
}

void stopEmergencySiren() {
  try {
    _safeDriveStopAlarm();
  } catch (_) {}
}

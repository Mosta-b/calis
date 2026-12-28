import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:wakelock_plus/wakelock_plus.dart';

/// Sound, vibration and screen-wake helpers. Every call is best-effort so a
/// missing platform feature never stops a workout.
class AppFeedback {
  AppFeedback._();

  static final AudioPlayer _player = AudioPlayer();

  /// Tests turn this off so no platform plugins are called in the test runner.
  static bool enabled = true;

  static Future<void> beep({int times = 1}) async {
    if (!enabled) return;
    for (var i = 0; i < times; i++) {
      try {
        await _player.stop();
        await _player.play(AssetSource('sounds/beep.wav'), volume: 0.9);
      } catch (_) {
        // No audio output available.
      }
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {
        // No vibrator available.
      }
      if (i < times - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 240));
      }
    }
  }

  static Future<void> lightTap() async {
    if (!enabled) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // Ignore.
    }
  }

  static Future<void> wakeLock(bool enabled) async {
    if (!AppFeedback.enabled) return;
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // The screen may still sleep on unsupported platforms.
    }
  }
}

import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen from auto-locking while a round timer runs.
///
/// [toggle] is the platform call; tests replace it to record calls.
class KeepAwake {
  static Future<void> Function(bool on) toggle = (on) => WakelockPlus.toggle(enable: on);

  /// Best effort: a platform without a wake lock simply keeps its normal
  /// auto-lock, and the deadline-based timer stays correct either way.
  static Future<void> set(bool on) async {
    try {
      await toggle(on);
    } catch (_) {}
  }
}

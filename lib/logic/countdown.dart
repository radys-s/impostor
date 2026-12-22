import 'package:clock/clock.dart';

/// A pausable countdown that measures time against the wall clock.
///
/// It stores a deadline instead of counting ticks, so time keeps passing while
/// the phone is locked or the app is in the background: whoever reads
/// [remaining] afterwards gets the true value.
class Countdown {
  Countdown(this.total, {DateTime Function()? now}) : _now = now ?? clock.now, _left = Duration(seconds: total);

  /// Length in seconds.
  final int total;
  final DateTime Function() _now;

  /// Set while running.
  DateTime? _deadline;

  /// Time left while paused.
  Duration _left;

  bool get running => _deadline != null && _timeLeft() > Duration.zero;

  /// Whole seconds left, rounded up, so "0:01" shows until the very end.
  int get remaining {
    final left = _timeLeft();
    if (left <= Duration.zero) return 0;
    return (left.inMilliseconds + 999) ~/ 1000;
  }

  bool get finished => _timeLeft() <= Duration.zero;

  Duration _timeLeft() {
    final deadline = _deadline;
    if (deadline == null) return _left;
    final left = deadline.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  void start() {
    if (_deadline != null || finished) return;
    _deadline = _now().add(_left);
  }

  void pause() {
    if (_deadline == null) return;
    _left = _timeLeft();
    _deadline = null;
  }

  void reset() {
    _deadline = null;
    _left = Duration(seconds: total);
  }
}

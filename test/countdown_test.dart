import 'package:flutter_test/flutter_test.dart';
import 'package:impostor/logic/countdown.dart';

void main() {
  late DateTime clock;
  Countdown make(int seconds) => Countdown(seconds, now: () => clock);

  setUp(() => clock = DateTime(2026, 12, 21, 20));

  test('keeps time across a gap with no ticks (phone asleep)', () {
    final c = make(120)..start();
    clock = clock.add(const Duration(seconds: 75));
    expect(c.remaining, 45);
    expect(c.running, isTrue);
  });

  test('finishes even when nobody looked at it for longer than the total', () {
    final c = make(60)..start();
    clock = clock.add(const Duration(minutes: 5));
    expect(c.remaining, 0);
    expect(c.finished, isTrue);
    expect(c.running, isFalse);
  });

  test('pause freezes the time left, start continues from it', () {
    final c = make(60)..start();
    clock = clock.add(const Duration(seconds: 20));
    c.pause();
    clock = clock.add(const Duration(minutes: 10));
    expect(c.remaining, 40);
    c.start();
    clock = clock.add(const Duration(seconds: 15));
    expect(c.remaining, 25);
  });

  test('rounds partial seconds up', () {
    final c = make(10)..start();
    clock = clock.add(const Duration(milliseconds: 9100));
    expect(c.remaining, 1);
  });

  test('reset restores the full length and stops', () {
    final c = make(30)..start();
    clock = clock.add(const Duration(seconds: 40));
    c.reset();
    expect(c.remaining, 30);
    expect(c.running, isFalse);
    expect(c.finished, isFalse);
  });

  test('start does nothing once finished', () {
    final c = make(5)..start();
    clock = clock.add(const Duration(seconds: 6));
    c.start();
    expect(c.running, isFalse);
    expect(c.remaining, 0);
  });
}

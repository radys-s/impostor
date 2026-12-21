import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:impostor/util/keep_awake.dart';

import 'app_flow_test.dart' show pumpApp, revealAll;

Future<void> startRound(WidgetTester tester, {required bool keepScreenOn}) async {
  await pumpApp(tester, prefs: {
    'players': ['Ana', 'Bob', 'Cyril'],
    'gameSettings': jsonEncode({'timerSeconds': 60, 'eventRate': 'off'}),
    'appSettings': jsonEncode({'keepScreenOn': keepScreenOn}),
  });
  await tester.tap(find.text('Rozdat karty'));
  await tester.pumpAndSettle();
  await revealAll(tester, 3);
}

void main() {
  late List<bool> wakeCalls;
  setUp(() {
    wakeCalls = [];
    KeepAwake.toggle = (on) async => wakeCalls.add(on);
  });

  testWidgets('timer counts down by the clock, pauses, and ends with time-up', (tester) async {
    await startRound(tester, keepScreenOn: false);
    expect(find.text('1:00'), findsOneWidget);

    await tester.tap(find.text('Klepni a spusť'));
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('0:40'), findsOneWidget);

    await tester.tap(find.text('Klepni pro pauzu'));
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('0:40'), findsOneWidget);

    await tester.tap(find.text('Klepni a spusť'));
    await tester.pump(const Duration(seconds: 41));
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('Čas! Klepni znovu'), findsOneWidget);
    // The setting is off, so the screen may lock as usual.
    expect(wakeCalls, isEmpty);
  });

  testWidgets('keep-screen-on holds a wake lock only while the timer runs', (tester) async {
    await startRound(tester, keepScreenOn: true);
    await tester.tap(find.text('Klepni a spusť'));
    await tester.pump(const Duration(seconds: 1));
    expect(wakeCalls, [true]);

    await tester.tap(find.text('Klepni pro pauzu'));
    await tester.pump();
    expect(wakeCalls, [true, false]);

    await tester.tap(find.text('Klepni a spusť'));
    await tester.pump(const Duration(seconds: 61));
    expect(find.text('Čas! Klepni znovu'), findsOneWidget);
    expect(wakeCalls, [true, false, true, false]);
  });
}

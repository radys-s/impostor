import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impostor/models/play_context.dart';
import 'package:impostor/ui/theme.dart';

void main() {
  for (final c in PlayContext.values) {
    for (final b in Brightness.values) {
      test('${c.name} ${b.name}: secondary text and chips are readable', () {
        final theme = buildTheme(b, c);
        final s = theme.colorScheme;
        for (final bg in [s.surface, s.surfaceContainerHigh, s.surfaceContainerHighest]) {
          expect(contrastRatio(s.onSurfaceVariant, bg), greaterThanOrEqualTo(4.5));
        }
        final chips = theme.chipTheme;
        // A selected option must stand out from the others (WCAG non-text 3:1)…
        expect(contrastRatio(chips.selectedColor!, chips.backgroundColor!), greaterThanOrEqualTo(3));
        // …and its label must be readable on it.
        expect(contrastRatio(s.onPrimary, chips.selectedColor!), greaterThanOrEqualTo(4.5));
      });
    }
  }

  test('legibleOn darkens a pale accent just enough, and keeps a readable one', () {
    const beige = Color(0xFFF3DFD2);
    const ink = Color(0xFF1F1A1C);
    final fixed = legibleOn(Party.yellow, beige, ink: ink);
    expect(contrastRatio(fixed, beige), greaterThanOrEqualTo(4.5));
    expect(fixed, isNot(ink));
    expect(legibleOn(ink, beige, ink: Colors.black), ink);
  });

  test('no text below TextSizes.caption (13 px) in lib/', () {
    final small = RegExp(r'fontSize:\s*(\d+(?:\.\d+)?)');
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final m in small.allMatches(lines[i])) {
          if (double.parse(m.group(1)!) < TextSizes.caption) offenders.add('${f.path}:${i + 1}');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Use TextSizes.caption (13) or larger; players read at arm\'s length.');
  });

  testWidgets('selected chip label uses onPrimary', (tester) async {
    final theme = buildTheme(Brightness.light, PlayContext.friends);
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Row(children: [
          ChoiceChip(label: const Text('Ano'), selected: true, onSelected: (_) {}),
          ChoiceChip(label: const Text('Ne'), selected: false, onSelected: (_) {}),
        ]),
      ),
    ));
    Color? colorOf(String text) => DefaultTextStyle.of(tester.element(find.text(text))).style.color;
    expect(colorOf('Ano'), theme.colorScheme.onPrimary);
    expect(colorOf('Ne'), theme.colorScheme.onSurface);
  });

  test('white text reads at 4.5:1 across every card gradient', () {
    final gradients = {
      for (final c in PlayContext.values) c.label: c.gradient,
      'Impostor': Party.impostor,
      'Players win': Party.civiliansWin,
      'Impostors win': Party.impostorsWin,
      'Jester wins': Party.jester,
    };
    for (final MapEntry(key: label, value: gradient) in gradients.entries) {
      final stops = gradient.colors;
      for (var i = 0; i <= 10; i++) {
        final c = Color.lerp(stops.first, stops.last, i / 10)!;
        expect(contrastRatio(Colors.white, c), greaterThanOrEqualTo(4.5), reason: '$label at ${i * 10} %');
      }
    }
  });

  test('the hold button label stays readable while it fills', () {
    for (final context in PlayContext.values) {
      for (final stop in context.gradient.colors) {
        final held = Color.alphaBlend(Party.holdFill, stop);
        expect(contrastRatio(Colors.white, held), greaterThanOrEqualTo(4.5), reason: context.label);
      }
    }
  });
}

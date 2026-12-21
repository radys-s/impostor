import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:impostor/data/app_state.dart';
import 'package:impostor/data/storage.dart';
import 'package:impostor/models/play_context.dart';
import 'package:impostor/screens/store_screen.dart';
import 'package:impostor/store/store.dart';
import 'package:impostor/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Store catalog with no packs: only the app's features are offered.
StoreClient storeClient() {
  final mock = MockClient((request) async {
    if (request.url.path.endsWith('store/catalog.json')) {
      return http.Response(jsonEncode(const {'plugins': <Map<String, dynamic>>[]}), 200);
    }
    return http.Response('not found', 404);
  });
  return StoreClient(client: mock, baseUrl: 'https://store.example/');
}

Future<void> pumpStore(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  bool aiAvailable = false,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues(prefs);
  final storage = await Storage.open();
  final state = AppState(storage, [fallbackPack]);
  await tester.pumpWidget(
    AppScope(
      state: state,
      child: MaterialApp(
        theme: buildTheme(Brightness.light, PlayContext.friends),
        home: StoreScreen(client: storeClient(), aiAvailable: aiAvailable),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AI without a server: no install button, note instead, others still offered', (tester) async {
    await pumpStore(tester, aiAvailable: false);
    // The AI tile keeps its description suffix and shows the note instead of the button.
    expect(find.textContaining('Server zatím není zapojený.'), findsOneWidget);
    expect(find.text('V této verzi zatím není k dispozici'), findsOneWidget);
    // Only the two other plugins (scores, voting) are installable.
    expect(find.text('Přidat'), findsNWidgets(2));
  });

  testWidgets('AI installed earlier is still removable without a server', (tester) async {
    await pumpStore(tester, prefs: {
      'features': ['ai-temata'],
    }, aiAvailable: false);
    // The AI tile shows "Odebrat" instead of the note.
    expect(find.text('Odebrat'), findsOneWidget);
    expect(find.text('V této verzi zatím není k dispozici'), findsNothing);
    // And the other two tiles are still installable.
    expect(find.text('Přidat'), findsNWidgets(2));
  });

  testWidgets('AI with a configured server can be installed', (tester) async {
    await pumpStore(tester, aiAvailable: true);
    // All three tiles are installable.
    expect(find.text('Přidat'), findsNWidgets(3));
    expect(find.text('V této verzi zatím není k dispozici'), findsNothing);
    expect(find.textContaining('Server zatím není zapojený.'), findsNothing);
  });
}

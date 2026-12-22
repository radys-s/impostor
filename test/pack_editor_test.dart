import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impostor/data/app_state.dart';
import 'package:impostor/data/storage.dart';
import 'package:impostor/main.dart';
import 'package:impostor/screens/pack_editor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the app with reduced motion (ambient loops would never settle),
/// opens a new pack's editor and returns the app state.
Future<AppState> pumpPackEditor(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues(prefs);
  final storage = await Storage.open();
  final state = AppState(storage, [fallbackPack]);
  await tester.pumpWidget(ImpostorApp(state: state));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Kamarádi'));
  await tester.pumpAndSettle();
  // Home -> the "all themes" tile -> Packs screen.
  await tester.tap(find.textContaining('Všechna témata'));
  await tester.pumpAndSettle();
  // AI is not installed, so the FAB opens the editor directly.
  await tester.tap(find.text('Nové téma'));
  await tester.pumpAndSettle();
  expect(find.byType(PackEditorScreen), findsOneWidget);
  return state;
}

void main() {
  testWidgets('Enter saves a word and opens a fresh empty dialog for the next one', (tester) async {
    await pumpPackEditor(tester);

    // First word.
    await tester.tap(find.text('Slovo'));
    await tester.pumpAndSettle();
    expect(find.text('Nové slovo'), findsOneWidget);
    expect(find.text('Tajné slovo'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'Brambora');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Brambora'), findsOneWidget);
    // The fresh, empty dialog is still open, ready for the next word.
    expect(find.text('Nové slovo'), findsOneWidget);
    expect(find.text('Tajné slovo'), findsOneWidget);

    // Second word.
    await tester.enterText(find.byType(TextField).at(1), 'Orevaček');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Orevaček'), findsOneWidget);
    expect(find.text('Nové slovo'), findsOneWidget);

    // Close the loop without adding anything.
    await tester.tap(find.text('Zrušit'));
    await tester.pumpAndSettle();
    expect(find.text('Nové slovo'), findsNothing);
    expect(find.text('Brambora'), findsOneWidget);
    expect(find.text('Orevaček'), findsOneWidget);
  });

  testWidgets('Hotovo saves and closes, without reopening', (tester) async {
    await pumpPackEditor(tester);

    await tester.tap(find.text('Slovo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Brambora');
    await tester.tap(find.text('Hotovo'));
    await tester.pumpAndSettle();

    expect(find.text('Nové slovo'), findsNothing);
    expect(find.text('Brambora'), findsOneWidget);
  });

  testWidgets('Enter on an empty field adds nothing and keeps the dialog open', (tester) async {
    await pumpPackEditor(tester);

    await tester.tap(find.text('Slovo'));
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Nové slovo'), findsOneWidget);
    expect(find.text('1 slov'), findsNothing);
    await tester.tap(find.text('Zrušit'));
    await tester.pumpAndSettle();
    expect(find.text('Nové slovo'), findsNothing);
  });

  testWidgets('a duplicate word keeps the dialog and everything typed in it', (tester) async {
    await pumpPackEditor(tester);

    await tester.tap(find.text('Slovo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'Brambora');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'brambora');
    await tester.enterText(find.byType(TextField).at(2), 'roste v zemi');
    await tester.tap(find.text('Hotovo'));
    await tester.pumpAndSettle();
    expect(find.text('Slovo „brambora“ už v tématu je'), findsOneWidget);
    expect(find.text('roste v zemi'), findsOneWidget);

    // Correcting the word saves it with the hint already typed.
    await tester.enterText(find.byType(TextField).at(1), 'Batát');
    await tester.tap(find.text('Hotovo'));
    await tester.pumpAndSettle();
    expect(find.text('Batát'), findsOneWidget);
    expect(find.text('nápověda: roste v zemi'), findsOneWidget);
  });

  testWidgets('the selected pack icon stays readable on the selected chip', (tester) async {
    await pumpPackEditor(tester);
    final scheme = Theme.of(tester.element(find.byType(PackEditorScreen))).colorScheme;
    final selected = tester.widget<ChoiceChip>(find.byWidgetPredicate((w) => w is ChoiceChip && w.selected));
    final icon = selected.label as Icon;
    expect(icon.color, scheme.onPrimary);
  });
}

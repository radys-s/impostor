import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:impostor/ui/theme.dart';
import 'package:impostor/ui/widgets.dart';

import 'app_flow_test.dart' show pumpApp;

void main() {
  Future<void> setWindow(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('desktop: content is capped and centred, backdrop stays full width', (tester) async {
    await setWindow(tester, const Size(1280, 800));
    await pumpApp(tester);
    final background = tester.getRect(find.byType(AmbientBackground).first);
    expect(background.width, 1280);
    final tile = tester.getRect(find.byType(PartyTile).first);
    expect(tile.width, lessThanOrEqualTo(Layout.maxContentWidth));
    expect(tile.center.dx, closeTo(640, 1));
  });

  testWidgets('narrow window: content uses the full width', (tester) async {
    await setWindow(tester, const Size(480, 844));
    await pumpApp(tester);
    final tile = tester.getRect(find.byType(PartyTile).first);
    // Only the 16 px side gutters are left.
    expect(tile.width, 480 - 32);
  });
}

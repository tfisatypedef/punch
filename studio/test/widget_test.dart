import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:punch/main.dart';

void main() {
  testWidgets('Punch app builds and shows home + browse', (WidgetTester tester) async {
    await tester.pumpWidget(const PunchApp());

    expect(find.text('PUNCH'), findsOneWidget);
    expect(find.text('Top Live Categories'), findsOneWidget);

    await tester.tap(find.text('Browse'));
    await tester.pumpAndSettle();

    expect(find.text('Browse'), findsWidgets);
  });

  testWidgets('Renders without overflow on a mobile viewport', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PunchApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Top Live Categories'), findsOneWidget);
  });
}

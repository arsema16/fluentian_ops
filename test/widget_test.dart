// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluentian_ops/main.dart';

void main() {
  testWidgets('tapping the Tasks tab opens the task management screen', (tester) async {
    await tester.pumpWidget(const FluentianApp());

    await tester.tap(find.byIcon(Icons.task));
    await tester.pumpAndSettle();

    expect(find.text('Task Management'), findsOneWidget);
    expect(find.text('Tasks Screen - Coming Soon'), findsNothing);
  });
}

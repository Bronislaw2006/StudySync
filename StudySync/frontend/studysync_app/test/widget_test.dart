import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studysync_app/app.dart';

void main() {
  testWidgets('StudySync app loads without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudySyncApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

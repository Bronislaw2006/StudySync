import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studysync_app/app.dart';

void main() {
  testWidgets('StudySync app loads without crashing',
      (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const StudySyncApp());

    // Let all frames settle
    await tester.pumpAndSettle();

    // Verify main navigation exists
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

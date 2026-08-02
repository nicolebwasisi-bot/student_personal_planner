import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_personal_planner/app.dart';

void main() {
  testWidgets('App boots to the splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PlannerApp()));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);

    // Let the splash screen's pending navigation timer fire so it doesn't
    // leak past the end of the test.
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}

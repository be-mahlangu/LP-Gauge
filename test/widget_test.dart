import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lpg_cylinder_estimator/main.dart';

void main() {
  testWidgets('App shell shows LP Gauge placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('LP Gauge'), findsWidgets);
    expect(find.text('Home placeholder'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });
}

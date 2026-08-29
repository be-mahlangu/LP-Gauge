import 'package:flutter_test/flutter_test.dart';

import 'package:lpg_cylinder_estimator/main.dart';

void main() {
  testWidgets('Cylinder size selection screen renders and supports one selection', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Go to Setup'));
    await tester.pumpAndSettle();

    expect(find.text('Select your cylinder size'), findsOneWidget);
    expect(find.text('2 kg'), findsOneWidget);
    expect(find.text('3 kg'), findsOneWidget);
    expect(find.text('5 kg'), findsOneWidget);
    expect(find.text('9 kg'), findsOneWidget);
    expect(find.text('14 kg'), findsOneWidget);
    expect(find.text('19 kg'), findsOneWidget);

    await tester.tap(find.text('9 kg'));
    await tester.pumpAndSettle();

    expect(find.text('9 kg'), findsOneWidget);
    expect(find.text('2 kg'), findsOneWidget);
  });
}

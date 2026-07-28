import 'package:flutter_test/flutter_test.dart';

import 'package:tasmiee/main.dart';

void main() {
  testWidgets('App renders login page', (WidgetTester tester) async {
    await tester.pumpWidget(const TasmieeApp());
    await tester.pumpAndSettle();

    expect(find.text('Tasmiee'), findsWidgets);
  });
}

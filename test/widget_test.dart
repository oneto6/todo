import 'package:carbide/carbide.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo/main.dart';

void main() {
  testWidgets('adds and completes a todo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(CarbonTextInput), 'Buy milk');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Buy milk'), findsOneWidget);

    await tester.tap(find.byType(CarbonCheckbox));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<CarbonCheckbox>(find.byType(CarbonCheckbox));
    expect(checkbox.value, isTrue);
  });
}

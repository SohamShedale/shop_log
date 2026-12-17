import 'package:flutter_test/flutter_test.dart';
import 'package:shop_log/main.dart';

void main() {
  testWidgets('Opens the visit form and returns to today', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text("Today's visits"), findsOneWidget);
    await tester.tap(find.text('Log a visit'));
    await tester.pumpAndSettle();
    expect(find.text("Today's visits"), findsNothing);
    expect(find.text('Log a visit'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text("Today's visits"), findsOneWidget);
  });
}

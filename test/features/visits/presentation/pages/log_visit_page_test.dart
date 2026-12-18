import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_log/features/visits/presentation/pages/log_visit_page.dart';

void main() {
  testWidgets('requires nonblank shop and outcome and accepts an empty note', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LogVisitPage()));
    final form = tester.state<FormState>(find.byType(Form));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '   ');
    expect(form.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter the shop name.'), findsOneWidget);
    expect(find.text('Enter the visit outcome.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'Corner Shop');
    await tester.enterText(fields.at(1), 'Owner requested a follow-up');
    expect(form.validate(), isTrue);
  });
}

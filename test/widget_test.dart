import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/main.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  testWidgets('Opens the visit form and returns to today', (tester) async {
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: LogVisit(_Repository()),
        child: const MyApp(),
      ),
    );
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

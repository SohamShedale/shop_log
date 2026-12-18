import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';
import 'package:shop_log/main.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  testWidgets('Opens the visit form and returns to today', (tester) async {
    final repository = _Repository();
    when(() => repository.readVisits()).thenAnswer((_) async => []);
    when(
      () => repository.visitChanges,
    ).thenAnswer((_) => const Stream.empty());
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LogVisit>.value(value: LogVisit(repository)),
          RepositoryProvider<GetTodayVisits>.value(
            value: GetTodayVisits(repository),
          ),
          RepositoryProvider<RetryVisitSync>.value(
            value: RetryVisitSync(repository),
          ),
        ],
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
    expect(find.text('Discard visit?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text("Today's visits"), findsOneWidget);
  });
}

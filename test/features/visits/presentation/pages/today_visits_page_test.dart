import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/theme/shop_log_theme.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  final today = DateTime(2026, 12, 18, 10);
  late _Repository repository;

  setUp(() {
    repository = _Repository();
  });

  Future<void> pumpTodayPage(WidgetTester tester) => tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LogVisit>.value(value: LogVisit(repository)),
        RepositoryProvider<GetTodayVisits>.value(
          value: GetTodayVisits(repository, now: () => today),
        ),
      ],
      child: MaterialApp(theme: ShopLogTheme.light, routes: AppRouter.routes),
    ),
  );

  testWidgets('renders loading and then empty state when no visits exist', (
    tester,
  ) async {
    final read = Completer<List<Visit>>();
    when(() => repository.readVisits()).thenAnswer((_) => read.future);

    await pumpTodayPage(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    read.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('No visits logged today'), findsOneWidget);
  });

  testWidgets('renders today visits and recovers from a load error', (
    tester,
  ) async {
    final visit = Visit(
      id: 'visit-1',
      createdAt: today,
      shopName: 'Corner Store',
      outcome: 'Restocked',
      note: 'Left two cases',
    );
    when(
      () => repository.readVisits(),
    ).thenAnswer((_) async => throw const FormatException('Corrupt store'));

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t load today’s visits.'), findsOneWidget);

    when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Corner Store'), findsOneWidget);
    expect(find.text('Restocked'), findsOneWidget);
    expect(find.text('Left two cases'), findsOneWidget);
  });

  testWidgets('displays labeled sync indicator with theme status colors', (
    tester,
  ) async {
    when(() => repository.readVisits()).thenAnswer(
      (_) async => [
        Visit(
          id: 'visit-1',
          createdAt: today,
          shopName: 'Pending Shop',
          outcome: 'Visited',
          syncStatus: VisitSyncStatus.pending,
        ),
        Visit(
          id: 'visit-2',
          createdAt: today,
          shopName: 'Synced Shop',
          outcome: 'Visited',
          syncStatus: VisitSyncStatus.synced,
        ),
        Visit(
          id: 'visit-3',
          createdAt: today,
          shopName: 'Failed Shop',
          outcome: 'Visited',
          syncStatus: VisitSyncStatus.failed,
        ),
      ],
    );

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();

    final colors = ShopLogTheme.light.colorScheme;
    expect(tester.widget<Text>(find.text('Pending')).style?.color, colors.pending);
    expect(tester.widget<Text>(find.text('Synced')).style?.color, colors.synced);
    expect(
      tester.widget<Text>(find.text('Sync failed')).style?.color,
      colors.syncFailed,
    );
  });
}

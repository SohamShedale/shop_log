import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/app/routing/app_router.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/theme/shop_log_theme.dart';
import 'package:shop_log/core/theme/tokens/app_colors.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  final today = DateTime(2026, 12, 18, 10);
  late _Repository repository;
  late StreamController<void> changes;

  setUp(() {
    repository = _Repository();
    changes = StreamController<void>.broadcast();
    when(() => repository.visitChanges).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  Future<void> pumpTodayPage(WidgetTester tester) => tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LogVisit>.value(value: LogVisit(repository)),
        RepositoryProvider<GetTodayVisits>.value(
          value: GetTodayVisits(repository, now: () => today),
        ),
        RepositoryProvider<RetryVisitSync>.value(
          value: RetryVisitSync(repository),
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

  testWidgets('refreshes list after saving and when stored sync status changes', (
    tester,
  ) async {
    final savedVisit = Visit(
      id: 'visit-1',
      createdAt: today,
      shopName: 'Fresh Market',
      outcome: 'Delivered',
      syncStatus: VisitSyncStatus.pending,
    );
    when(() => repository.readVisits()).thenAnswer((_) async => []);
    when(
      () => repository.logVisit(
        shopName: 'Fresh Market',
        outcome: 'Delivered',
        note: null,
      ),
    ).thenAnswer((_) async => savedVisit);
    when(() => repository.syncVisit(savedVisit.id)).thenAnswer((_) async {});

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();
    expect(find.text('No visits logged today'), findsOneWidget);

    await tester.tap(find.text('Log a visit'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Fresh Market');
    await tester.enterText(fields.at(1), 'Delivered');
    when(() => repository.readVisits()).thenAnswer((_) async => [savedVisit]);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Fresh Market'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    when(
      () => repository.readVisits(),
    ).thenAnswer((_) async => [savedVisit.withSyncStatus(VisitSyncStatus.synced)]);
    changes.add(null);
    await tester.pumpAndSettle();

    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('Pending'), findsNothing);
  });

  testWidgets('offers retry for stored unsynced visits and updates on sync', (
    tester,
  ) async {
    final failedVisit = Visit(
      id: 'visit-1',
      createdAt: today,
      shopName: 'Corner Store',
      outcome: 'Restocked',
      syncStatus: VisitSyncStatus.failed,
    );
    when(() => repository.readVisits()).thenAnswer((_) async => [failedVisit]);
    when(() => repository.retryUnsyncedVisits()).thenAnswer((_) async {
      when(() => repository.readVisits()).thenAnswer(
        (_) async => [failedVisit.withSyncStatus(VisitSyncStatus.synced)],
      );
      changes.add(null);
    });

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();

    expect(find.text('Sync failed'), findsOneWidget);
    expect(find.text('Retry sync'), findsOneWidget);

    await tester.tap(find.text('Retry sync'));
    await tester.pumpAndSettle();

    verify(() => repository.retryUnsyncedVisits()).called(1);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('Retry sync'), findsNothing);
  });

  testWidgets('handles missing visit photo file gracefully', (tester) async {
    final visitWithMissingPhoto = Visit(
      id: 'visit-1',
      createdAt: today,
      shopName: 'Corner Store',
      outcome: 'Restocked',
      photoPath: '/tmp/missing_shoplog_photo_12345.jpg',
    );
    when(
      () => repository.readVisits(),
    ).thenAnswer((_) async => [visitWithMissingPhoto]);

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();

    expect(find.text('Corner Store'), findsOneWidget);
    expect(find.text('Photo unavailable'), findsOneWidget);
  });

  testWidgets('filters visits by sync status and opens visit detail sheet', (
    tester,
  ) async {
    when(() => repository.readVisits()).thenAnswer(
      (_) async => [
        Visit(
          id: 'v1',
          createdAt: today,
          shopName: 'Alpha Mart',
          outcome: 'Delivered',
          syncStatus: VisitSyncStatus.synced,
        ),
        Visit(
          id: 'v2',
          createdAt: today,
          shopName: 'Beta Shop',
          outcome: 'Closed',
          note: 'Try tomorrow morning',
          syncStatus: VisitSyncStatus.failed,
        ),
      ],
    );

    await pumpTodayPage(tester);
    await tester.pumpAndSettle();

    expect(find.text('Alpha Mart'), findsOneWidget);
    expect(find.text('Beta Shop'), findsOneWidget);

    await tester.tap(find.text('Synced (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha Mart'), findsOneWidget);
    expect(find.text('Beta Shop'), findsNothing);

    await tester.tap(find.text('Needs sync (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha Mart'), findsNothing);
    expect(find.text('Beta Shop'), findsOneWidget);

    await tester.tap(find.text('Beta Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Retry sync now'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  final today = DateTime(2026, 12, 18, 9, 30);
  final visit = Visit(
    id: 'visit-1',
    createdAt: today,
    shopName: 'Corner Store',
    outcome: 'Restocked',
  );
  late _Repository repository;
  late GetTodayVisits getTodayVisits;
  late RetryVisitSync retryVisitSync;
  late StreamController<void> changes;

  setUp(() {
    repository = _Repository();
    changes = StreamController<void>.broadcast();
    when(() => repository.visitChanges).thenAnswer((_) => changes.stream);
    getTodayVisits = GetTodayVisits(repository, now: () => today);
    retryVisitSync = RetryVisitSync(repository);
  });

  tearDown(() => changes.close());

  test('starts in the loading state', () {
    final bloc = TodayVisitsBloc(getTodayVisits, retryVisitSync);
    expect(bloc.state, const TodayVisitsLoading());
    return bloc.close();
  });

  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits empty state when no visits exist for today',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => []);
      return TodayVisitsBloc(getTodayVisits, retryVisitSync);
    },
    act: (bloc) => bloc.add(const TodayVisitsRequested()),
    expect: () => [const TodayVisitsEmpty()],
  );

  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits data state with today visits',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
      return TodayVisitsBloc(getTodayVisits, retryVisitSync);
    },
    act: (bloc) => bloc.add(const TodayVisitsRequested()),
    expect: () => [
      TodayVisitsData([visit]),
    ],
  );

  final error = const FormatException('Corrupt visit store');
  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits failure on storage error and reloads on retry',
    build: () => TodayVisitsBloc(getTodayVisits, retryVisitSync),
    act: (bloc) async {
      when(() => repository.readVisits()).thenAnswer((_) async => throw error);
      final failed = bloc.stream.firstWhere((s) => s is TodayVisitsFailure);
      bloc.add(const TodayVisitsRequested());
      await failed;
      when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
      bloc.add(const TodayVisitsRequested());
    },
    expect: () => [
      const TodayVisitsFailure(),
      const TodayVisitsLoading(),
      TodayVisitsData([visit]),
    ],
    errors: () => [same(error)],
  );

  final syncedVisit = visit.withSyncStatus(VisitSyncStatus.synced);
  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'refreshes without loading state when stored visits change',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
      return TodayVisitsBloc(getTodayVisits, retryVisitSync);
    },
    act: (bloc) async {
      bloc.add(const TodayVisitsRequested());
      await bloc.stream.firstWhere((s) => s is TodayVisitsData);
      when(
        () => repository.readVisits(),
      ).thenAnswer((_) async => [syncedVisit]);
      changes.add(null);
    },
    expect: () => [
      TodayVisitsData([visit]),
      TodayVisitsData([syncedVisit]),
    ],
  );

  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'retries unsynced visits and clears retrying flag when done',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
      when(() => repository.retryUnsyncedVisits()).thenAnswer((_) async {
        when(
          () => repository.readVisits(),
        ).thenAnswer((_) async => [syncedVisit]);
      });
      return TodayVisitsBloc(getTodayVisits, retryVisitSync);
    },
    act: (bloc) async {
      bloc.add(const TodayVisitsRequested());
      await bloc.stream.firstWhere((s) => s is TodayVisitsData);
      bloc.add(const TodayVisitsRetryRequested());
    },
    expect: () => [
      TodayVisitsData([visit]),
      TodayVisitsData([visit], retrying: true),
      TodayVisitsData([syncedVisit]),
    ],
    verify: (_) => verify(() => repository.retryUnsyncedVisits()).called(1),
  );
}

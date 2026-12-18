import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/presentation/bloc/today_visits_bloc.dart';

class _LocalRepository extends Mock implements LocalVisitRepository {}

void main() {
  final today = DateTime(2026, 12, 18, 9, 30);
  final visit = Visit(
    id: 'visit-1',
    createdAt: today,
    shopName: 'Corner Store',
    outcome: 'Restocked',
  );
  late _LocalRepository repository;
  late GetTodayVisits getTodayVisits;

  setUp(() {
    repository = _LocalRepository();
    getTodayVisits = GetTodayVisits(repository, now: () => today);
  });

  test('starts in the loading state', () {
    final bloc = TodayVisitsBloc(getTodayVisits);
    expect(bloc.state, const TodayVisitsLoading());
    return bloc.close();
  });

  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits empty state when no visits exist for today',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => []);
      return TodayVisitsBloc(getTodayVisits);
    },
    act: (bloc) => bloc.add(const TodayVisitsRequested()),
    expect: () => [const TodayVisitsEmpty()],
  );

  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits data state with today visits',
    build: () {
      when(() => repository.readVisits()).thenAnswer((_) async => [visit]);
      return TodayVisitsBloc(getTodayVisits);
    },
    act: (bloc) => bloc.add(const TodayVisitsRequested()),
    expect: () => [
      TodayVisitsData([visit]),
    ],
  );

  final error = const FormatException('Corrupt visit store');
  blocTest<TodayVisitsBloc, TodayVisitsState>(
    'emits failure on storage error and reloads on retry',
    build: () => TodayVisitsBloc(getTodayVisits),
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
}

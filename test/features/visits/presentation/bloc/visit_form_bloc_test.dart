import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';
import 'package:shop_log/features/visits/presentation/bloc/visit_form_bloc.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  const submit = VisitFormSubmitted(
    shopName: 'Market',
    outcome: 'Open',
    note: 'Follow up',
  );
  final visit = Visit(
    id: 'visit-1',
    createdAt: DateTime.utc(2026),
    shopName: submit.shopName,
    outcome: submit.outcome,
    note: submit.note,
  );
  late _Repository repository;
  Future<Visit> logCall() => repository.logVisit(
    shopName: submit.shopName,
    outcome: submit.outcome,
    note: submit.note,
  );
  setUp(() {
    repository = _Repository();
    when(() => repository.syncVisit(visit.id)).thenAnswer((_) async {});
  });

  blocTest<VisitFormBloc, VisitFormState>(
    'saves only once for repeated submissions',
    build: () => VisitFormBloc(LogVisit(repository)),
    act: (bloc) async {
      final write = Completer<Visit>();
      when(logCall).thenAnswer((_) => write.future);
      bloc
        ..add(submit)
        ..add(submit);
      await Future<void>.delayed(Duration.zero);
      final saved = bloc.stream.firstWhere((s) => s == VisitFormState.saved);
      write.complete(visit);
      await saved;
      bloc.add(submit);
    },
    expect: () => [VisitFormState.saving, VisitFormState.saved],
    verify: (_) => verify(logCall).called(1),
  );

  final error = StateError('Write failed');
  blocTest<VisitFormBloc, VisitFormState>(
    'allows another submission after a local save fails',
    build: () => VisitFormBloc(LogVisit(repository)),
    act: (bloc) async {
      when(logCall).thenAnswer((_) async => throw error);
      final failed = bloc.stream.firstWhere((s) => s == VisitFormState.failure);
      bloc.add(submit);
      await failed;
      when(logCall).thenAnswer((_) async => visit);
      bloc.add(submit);
    },
    expect: () => [
      VisitFormState.saving,
      VisitFormState.failure,
      VisitFormState.saving,
      VisitFormState.saved,
    ],
    errors: () => [same(error)],
  );
}

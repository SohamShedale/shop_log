import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';

class _Repository extends Mock implements VisitRepository {}

void main() {
  late _Repository repository;
  late LogVisit logVisit;
  setUp(() {
    repository = _Repository();
    logVisit = LogVisit(repository);
  });

  test(
    'waits for local save and returns while delivery is outstanding',
    () async {
      final save = Completer<Visit>();
      final delivery = Completer<void>();
      final visit = Visit(
        id: 'v1',
        createdAt: DateTime.utc(2026),
        shopName: 'Market',
        outcome: 'Open',
        note: 'Restocked',
      );
      when(
        () => repository.logVisit(
          shopName: 'Market',
          outcome: 'Open',
          note: 'Restocked',
        ),
      ).thenAnswer((_) => save.future);
      when(() => repository.syncVisit(visit.id))
          .thenAnswer((_) => delivery.future);

      final result = logVisit(
        shopName: 'Market',
        outcome: 'Open',
        note: 'Restocked',
      );
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => repository.syncVisit(any()));
      save.complete(visit);
      expect(await result, same(visit));
      verify(() => repository.syncVisit(visit.id)).called(1);
      delivery.completeError(Exception('unavailable'));
      await Future<void>.delayed(Duration.zero);
    },
  );

  test('propagates the save error and skips delivery', () async {
    final error = StateError('Storage unavailable');
    when(() => repository.logVisit(shopName: 'Market', outcome: 'Open'))
        .thenAnswer((_) async => throw error);
    await expectLater(
      logVisit(shopName: 'Market', outcome: 'Open'),
      throwsA(same(error)),
    );
    verifyNever(() => repository.syncVisit(any()));
  });
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/data/repositories/stored_visit_repository.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

class _Preferences extends Mock implements SharedPreferencesAsync {}

void main() {
  const key = VisitLocalDataSource.storageKey;
  final preferences = _Preferences();
  StoredVisitRepository repository() => StoredVisitRepository(
    VisitLocalDataSource(PreferencesService(preferences)),
  );

  test('saved pending visits can be read by a new repository', () async {
    final values = <String, Object?>{};
    when(() => preferences.getAll(allowList: {key}))
        .thenAnswer((_) async => values);
    when(() => preferences.setString(key, any())).thenAnswer((call) async {
      values[key] = call.positionalArguments[1];
    });
    final repo = repository();
    final first = await repo.logVisit(
      shopName: 'Market',
      outcome: 'Open',
      note: 'Follow up',
    );
    final second = await repo.logVisit(shopName: 'Market', outcome: 'Closed');
    final saved = await repository().readVisits();

    expect(first.id, isNot(second.id));
    expect(saved.map((v) => v.id), [first.id, second.id]);
    expect(saved.first.createdAt, first.createdAt);
    expect(saved.first.syncStatus, VisitSyncStatus.pending);
    expect(saved.first.note, 'Follow up');
  });

  test('a delayed write failure reaches the logging caller', () async {
    when(() => preferences.getAll(allowList: {key}))
        .thenAnswer((_) async => {});
    final write = Completer<void>();
    final started = Completer<void>();
    when(() => preferences.setString(key, any())).thenAnswer((_) {
      started.complete();
      return write.future;
    });
    final failure = StateError('write failed');
    final check = expectLater(
      repository().logVisit(shopName: 'Market', outcome: 'Open'),
      throwsA(same(failure)),
    );
    await started.future;
    write.completeError(failure);
    await check;
  });
}

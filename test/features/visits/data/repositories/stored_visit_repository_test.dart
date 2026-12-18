import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/datasources/local_visit_sync_stub.dart';
import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/data/datasources/visit_sync_adapter.dart';
import 'package:shop_log/features/visits/data/repositories/stored_visit_repository.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

class _Preferences extends Mock implements SharedPreferencesAsync {}

class _MockSyncAdapter extends Mock implements VisitSyncAdapter {}

class _RecordingAdapter implements VisitSyncAdapter {
  final sent = <String>[];
  final delivery = Completer<VisitDeliveryResult>();

  @override
  Future<VisitDeliveryResult> send(Visit visit) {
    sent.add(visit.id);
    return delivery.future;
  }
}

void main() {
  const key = VisitLocalDataSource.storageKey;
  final preferences = _Preferences();
  StoredVisitRepository repository() => StoredVisitRepository(
    VisitLocalDataSource(PreferencesService(preferences)),
    LocalVisitSyncStub(),
  );

  void useStoredPreferences() {
    final values = <String, Object?>{};
    when(() => preferences.getAll(allowList: {key}))
        .thenAnswer((_) async => values);
    when(() => preferences.setString(key, any())).thenAnswer((call) async {
      values[key] = call.positionalArguments[1];
    });
  }

  test('saved pending visits can be read by a new repository', () async {
    useStoredPreferences();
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

  test('retries the same saved ID and skips an already synced visit', () async {
    useStoredPreferences();
    final repo = repository();
    final visit = await repo.logVisit(shopName: 'Market', outcome: 'Open');
    await repo.syncVisit(visit.id);
    expect(
      (await repository().readVisits()).single.syncStatus,
      VisitSyncStatus.failed,
    );

    await repo.syncVisit(visit.id);
    final saved = (await repository().readVisits()).single;
    expect(saved.id, visit.id);
    expect(saved.createdAt, visit.createdAt);
    expect(saved.syncStatus, VisitSyncStatus.synced);

    // A fresh stub would reject the first delivery if the repository resent it.
    await repository().syncVisit(visit.id);
    expect((await repo.readVisits()).single.syncStatus, VisitSyncStatus.synced);
  });

  test(
    'overlapping retries share sends for outstanding visits across dates',
    () async {
      useStoredPreferences();
      final store = VisitLocalDataSource(PreferencesService(preferences));
      final adapter = _RecordingAdapter();
      final repo = StoredVisitRepository(store, adapter);
      for (final status in VisitSyncStatus.values) {
        await store.saveVisit(
          Visit(
            id: status.name,
            shopName: 'Market',
            outcome: 'Open',
            createdAt: DateTime.utc(2026, 1, status.index + 1),
            syncStatus: status,
          ),
        );
      }
      final batch = repo.retryUnsyncedVisits();
      expect(repo.retryUnsyncedVisits(), same(batch));
      final single = repo.syncVisit('failed');
      adapter.delivery.complete(VisitDeliveryResult.accepted);
      await Future.wait([batch, single]);

      expect(adapter.sent, unorderedEquals(['pending', 'failed']));
      expect(
        (await repo.readVisits()).map((v) => v.syncStatus),
        everyElement(VisitSyncStatus.synced),
      );
    },
  );

  test('a failed batch read allows a new retry pass', () async {
    when(() => preferences.getAll(allowList: {key}))
        .thenThrow(StateError('offline store'));
    final repo = repository();
    await expectLater(repo.retryUnsyncedVisits(), throwsStateError);
    useStoredPreferences();
    await repo.retryUnsyncedVisits();
  });

  test('fails first send, retries the same saved ID, and succeeds', () async {
    useStoredPreferences();
    registerFallbackValue(
      Visit(
        id: 'fallback',
        createdAt: DateTime.utc(2026),
        shopName: 'Market',
        outcome: 'Open',
      ),
    );
    final adapter = _MockSyncAdapter();
    final repo = StoredVisitRepository(
      VisitLocalDataSource(PreferencesService(preferences)),
      adapter,
    );
    final saved = await repo.logVisit(shopName: 'Market', outcome: 'Open');

    when(
      () => adapter.send(any()),
    ).thenAnswer((_) async => VisitDeliveryResult.unavailable);
    await repo.syncVisit(saved.id);
    expect(
      (await repo.readVisits()).single.syncStatus,
      VisitSyncStatus.failed,
    );

    when(
      () => adapter.send(any()),
    ).thenAnswer((_) async => VisitDeliveryResult.accepted);
    await repo.retryUnsyncedVisits();

    final visits = await repo.readVisits();
    expect(visits, hasLength(1));
    expect(visits.single.id, saved.id);
    expect(visits.single.syncStatus, VisitSyncStatus.synced);
    final captured = verify(() => adapter.send(captureAny())).captured;
    expect(captured.cast<Visit>().map((v) => v.id), [saved.id, saved.id]);
  });
}

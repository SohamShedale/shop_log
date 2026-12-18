import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/data/models/visit_record.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync {}

void main() {
  const key = VisitLocalDataSource.storageKey;
  late _MockPreferences preferences;
  late VisitLocalDataSource source;

  setUp(() {
    preferences = _MockPreferences();
    source = VisitLocalDataSource(PreferencesService(preferences));
  });

  void store(Map<String, Object?> values) {
    when(() => preferences.getAll(allowList: {key}))
        .thenAnswer((_) async => values);
  }

  test('first launch and a stored empty list both return no visits', () async {
    store({});
    expect(await source.readVisits(), isEmpty);
    store({key: '[]'});
    expect(await source.readVisits(), isEmpty);
  });

  test('reads saved visits across dates in stored order', () async {
    final visits = [1, 2].map(
      (day) => Visit(
        id: 'visit-$day',
        createdAt: DateTime.utc(2026, 12, day),
        shopName: 'Corner Shop',
        outcome: 'Visited',
      ),
    );
    store({key: jsonEncode(visits.map(VisitRecord.toJson).toList())});
    expect((await source.readVisits()).map((v) => v.id), [
      'visit-1',
      'visit-2',
    ]);
  });

  test('rejects unreadable values and malformed records', () async {
    for (final value in [null, 7, '', '{}', '[{"version":999}]']) {
      store({key: value});
      await expectLater(source.readVisits(), throwsFormatException);
    }
  });

  test('propagates preference read failures', () async {
    final error = StateError('Storage unavailable');
    when(() => preferences.getAll(allowList: {key})).thenThrow(error);
    await expectLater(source.readVisits(), throwsA(same(error)));
  });

  test(
    'overlapping saves retain other visits and replace the matching ID',
    () async {
      final values = <String, Object?>{};
      store(values);
      when(() => preferences.setString(key, any())).thenAnswer((call) async {
        values[key] = call.positionalArguments[1];
      });
      final first = Visit(
        id: 'a',
        createdAt: DateTime.utc(2026),
        shopName: 'A',
        outcome: 'Open',
      );
      final second = Visit(
        id: 'b',
        createdAt: first.createdAt,
        shopName: 'B',
        outcome: 'Closed',
      );
      final otherSource = VisitLocalDataSource(PreferencesService(preferences));
      await Future.wait([
        source.saveVisit(first),
        otherSource.saveVisit(second),
        source.saveVisit(first.withSyncStatus(VisitSyncStatus.synced)),
      ]);
      final saved = await otherSource.readVisits();
      expect(saved.map((v) => v.id), ['a', 'b']);
      expect(saved.map((v) => v.syncStatus), [
        VisitSyncStatus.synced,
        VisitSyncStatus.pending,
      ]);
    },
  );

  test(
    'a failed read preserves storage and allows a subsequent save',
    () async {
      final visit = Visit(
        id: 'a',
        createdAt: DateTime.utc(2026),
        shopName: 'A',
        outcome: 'Open',
      );
      store({key: 'corrupt'});
      await expectLater(source.saveVisit(visit), throwsFormatException);
      verifyNever(() => preferences.setString(key, any()));
      store({});
      when(() => preferences.setString(key, any())).thenAnswer((_) async {});
      await source.saveVisit(visit);
      verify(() => preferences.setString(key, any())).called(1);
    },
  );
}

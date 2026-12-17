import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
}

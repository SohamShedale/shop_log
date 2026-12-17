import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shop_log/features/visits/data/models/visit_record.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

void main() {
  final visit = Visit(
    id: 'local-42',
    createdAt: DateTime.parse('2026-12-18T00:01:02.123456+05:30'),
    shopName: 'Corner Shop',
    outcome: 'Visited',
    note: 'Owner said "come back tomorrow".',
  );

  test('JSON round trip preserves identity, microseconds and sync state', () {
    for (final status in VisitSyncStatus.values) {
      final json = jsonEncode(VisitRecord.toJson(visit.withSyncStatus(status)));
      final restored = VisitRecord.fromJson(jsonDecode(json));
      expect(restored.id, visit.id);
      expect(restored.createdAt, visit.createdAt);
      expect(restored.shopName, visit.shopName);
      expect(restored.outcome, visit.outcome);
      expect(restored.note, visit.note);
      expect(restored.syncStatus, status);
    }
  });

  test('accepts an omitted note and rejects unknown record versions', () {
    final json = VisitRecord.toJson(visit)..remove('note');
    expect(VisitRecord.fromJson(json).note, isNull);
    json['version'] = 2;
    expect(() => VisitRecord.fromJson(json), throwsFormatException);
  });
}

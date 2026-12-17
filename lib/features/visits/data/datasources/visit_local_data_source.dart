import 'dart:convert';

import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/models/visit_record.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

final class VisitLocalDataSource {
  VisitLocalDataSource(this._preferences);

  static const storageKey = 'shoplog.visits';
  final PreferencesService _preferences;

  Future<List<Visit>> readVisits() async {
    final value = await _preferences.readString(storageKey);
    if (value == null) return [];

    final records = jsonDecode(value);
    if (records is! List<Object?>) {
      throw const FormatException('Expected a JSON list of visits.');
    }
    return records.map(VisitRecord.fromJson).toList();
  }
}

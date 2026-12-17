import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_log/features/visits/data/models/visit_record.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

final class VisitLocalDataSource {
  VisitLocalDataSource(this._preferences);

  static const storageKey = 'shoplog.visits';
  final SharedPreferencesAsync _preferences;

  Future<List<Visit>> readVisits() async {
    final stored = await _preferences.getAll(allowList: {storageKey});
    if (!stored.containsKey(storageKey)) return [];

    final value = stored[storageKey];
    if (value is! String) {
      throw const FormatException('Expected a string in visit storage.');
    }
    final records = jsonDecode(value);
    if (records is! List<Object?>) {
      throw const FormatException('Expected a JSON list of visits.');
    }
    return records.map(VisitRecord.fromJson).toList();
  }
}

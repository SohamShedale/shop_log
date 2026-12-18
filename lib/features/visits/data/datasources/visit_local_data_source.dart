import 'dart:async';
import 'dart:convert';

import 'package:shop_log/core/storage/preferences_service.dart';
import 'package:shop_log/features/visits/data/models/visit_record.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

final class VisitLocalDataSource {
  VisitLocalDataSource(this._preferences);

  static const storageKey = 'shoplog.visits';
  // All instances in this isolate update the same preference key.
  static Future<void> _pendingWrites = Future<void>.value();
  static final StreamController<void> _changes =
      StreamController<void>.broadcast();

  final PreferencesService _preferences;

  Stream<void> get changes => _changes.stream;

  Future<List<Visit>> readVisits() async {
    final value = await _preferences.readString(storageKey);
    if (value == null) return [];

    final records = jsonDecode(value);
    if (records is! List<Object?>) {
      throw const FormatException('Expected a JSON list of visits.');
    }
    return records.map(VisitRecord.fromJson).toList();
  }

  Future<void> saveVisit(Visit visit) {
    final write = _pendingWrites.then((_) => _upsertVisit(visit));
    // Report errors to this caller while allowing the next save to proceed.
    _pendingWrites = write.catchError((Object _) {});
    return write;
  }

  Future<void> _upsertVisit(Visit visit) async {
    final visits = await readVisits();
    final index = visits.indexWhere((existing) => existing.id == visit.id);
    if (index < 0) {
      visits.add(visit);
    } else {
      visits[index] = visit;
    }
    final records = visits.map(VisitRecord.toJson).toList();
    await _preferences.writeString(storageKey, jsonEncode(records));
    _changes.add(null);
  }
}

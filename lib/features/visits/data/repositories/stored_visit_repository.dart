import 'dart:math';

import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';

final class StoredVisitRepository implements LocalVisitRepository {
  StoredVisitRepository(this._store);

  final VisitLocalDataSource _store;
  final Random _random = Random.secure();

  @override
  Future<List<Visit>> readVisits() => _store.readVisits();

  @override
  Future<Visit> logVisit({
    required String shopName,
    required String outcome,
    String? note,
  }) async {
    final id = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final visit = Visit(
      id: id,
      createdAt: DateTime.now(),
      shopName: shopName,
      outcome: outcome,
      note: note,
    );
    await _store.saveVisit(visit);
    return visit;
  }
}

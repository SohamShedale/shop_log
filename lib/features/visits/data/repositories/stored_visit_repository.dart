import 'dart:math';

import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/data/datasources/visit_local_data_source.dart';
import 'package:shop_log/features/visits/data/datasources/visit_sync_adapter.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';

final class StoredVisitRepository implements VisitRepository {
  StoredVisitRepository(this._store, this._adapter);

  final VisitLocalDataSource _store;
  final VisitSyncAdapter _adapter;
  final _activeSyncs = <String, Future<void>>{};
  Future<void>? _activeRetry;
  final Random _random = Random.secure();

  @override
  Stream<void> get visitChanges => _store.changes;

  @override
  Future<List<Visit>> readVisits() => _store.readVisits();

  @override
  Future<Visit> logVisit({
    required String shopName,
    required String outcome,
    String? note,
    String? photoPath,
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
      photoPath: photoPath,
    );
    await _store.saveVisit(visit);
    return visit;
  }

  @override
  Future<void> retryUnsyncedVisits() =>
      _activeRetry ??= _retryOutstanding().whenComplete(() {
        _activeRetry = null;
      });

  Future<void> _retryOutstanding() async {
    final visits = await readVisits();
    await Future.wait([
      for (final visit in visits)
        if (visit.syncStatus != VisitSyncStatus.synced) syncVisit(visit.id),
    ]);
  }

  @override
  Future<void> syncVisit(String visitId) => _activeSyncs.putIfAbsent(
    visitId,
    () => _syncVisit(visitId).whenComplete(() {
      _activeSyncs.remove(visitId);
    }),
  );

  Future<void> _syncVisit(String visitId) async {
    final visits = await readVisits();
    final visit = visits.firstWhere(
      (visit) => visit.id == visitId,
      orElse: () => throw StateError('Unknown visit ID: $visitId'),
    );
    if (visit.syncStatus == VisitSyncStatus.synced) return;

    final VisitDeliveryResult result;
    try {
      result = await _adapter.send(visit);
    } on Exception {
      await _store.saveVisit(visit.withSyncStatus(VisitSyncStatus.failed));
      rethrow;
    }
    final status = switch (result) {
      VisitDeliveryResult.accepted => VisitSyncStatus.synced,
      VisitDeliveryResult.unavailable => VisitSyncStatus.failed,
    };
    await _store.saveVisit(visit.withSyncStatus(status));
  }
}

import 'dart:async';
import 'dart:developer' as developer;

import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';

final class LogVisit {
  const LogVisit(this._repository);

  final VisitRepository _repository;

  Future<Visit> call({
    required String shopName,
    required String outcome,
    String? note,
    String? photoPath,
  }) async {
    final saved = await _repository.logVisit(
      shopName: shopName,
      outcome: outcome,
      note: note,
      photoPath: photoPath,
    );
    unawaited(_syncSavedVisit(saved.id));
    return saved;
  }

  Future<void> _syncSavedVisit(String id) async {
    try {
      await _repository.syncVisit(id);
    } catch (error, stack) {
      // The local save succeeded; the repository retains the visit for retry.
      developer.log(
        'Background visit sync failed',
        name: 'ShopLog',
        error: error,
        stackTrace: stack,
      );
    }
  }
}

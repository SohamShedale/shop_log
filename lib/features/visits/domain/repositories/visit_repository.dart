import 'package:shop_log/features/visits/domain/entities/visit.dart';

abstract interface class LocalVisitRepository {
  /// Notifies listeners after a local visit write completes.
  Stream<void> get visitChanges;

  /// Reads all locally saved visits across dates, including unsynced visits.
  /// An empty store yields an empty list. Storage errors propagate to the caller.
  Future<List<Visit>> readVisits();

  /// Assigns an ID and timestamp and saves the pending visit locally.
  /// Completes after the local write succeeds, independently of network sync.
  Future<Visit> logVisit({
    required String shopName,
    required String outcome,
    String? note,
    String? photoPath,
  });
}

abstract interface class VisitRepository implements LocalVisitRepository {
  /// Attempts delivery of an existing visit using its original ID. Already
  /// synced visits are skipped. A delivery failure leaves the visit retryable.
  Future<void> syncVisit(String visitId);

  /// Retries pending and failed visits across all dates, preserving their IDs.
  Future<void> retryUnsyncedVisits();
}

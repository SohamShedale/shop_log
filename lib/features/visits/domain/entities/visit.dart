enum VisitSyncStatus { pending, synced, failed }

final class Visit {
  Visit({
    required this.id,
    required DateTime createdAt,
    required this.shopName,
    required this.outcome,
    this.note,
    this.syncStatus = VisitSyncStatus.pending,
  }) : createdAt = createdAt.toUtc();

  final String id;
  final DateTime createdAt;
  final String shopName;
  final String outcome;
  final String? note;
  final VisitSyncStatus syncStatus;

  Visit withSyncStatus(VisitSyncStatus status) => Visit(
    id: id,
    createdAt: createdAt,
    shopName: shopName,
    outcome: outcome,
    note: note,
    syncStatus: status,
  );
}

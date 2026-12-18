import 'package:shop_log/core/constants/app_enums.dart';

final class Visit {
  Visit({
    required this.id,
    required DateTime createdAt,
    required this.shopName,
    required this.outcome,
    this.note,
    this.photoPath,
    this.syncStatus = VisitSyncStatus.pending,
  }) : createdAt = createdAt.toUtc();

  final String id;
  final DateTime createdAt;
  final String shopName;
  final String outcome;
  final String? note;
  final String? photoPath;
  final VisitSyncStatus syncStatus;

  Visit withSyncStatus(VisitSyncStatus status) => Visit(
    id: id,
    createdAt: createdAt,
    shopName: shopName,
    outcome: outcome,
    note: note,
    photoPath: photoPath,
    syncStatus: status,
  );
}

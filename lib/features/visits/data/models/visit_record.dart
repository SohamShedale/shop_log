import 'package:shop_log/features/visits/domain/entities/visit.dart';

abstract final class VisitRecord {
  static const _version = 1;
  static const _statusCodes = {
    VisitSyncStatus.pending: 'pending',
    VisitSyncStatus.synced: 'synced',
    VisitSyncStatus.failed: 'failed',
  };

  static Map<String, Object?> toJson(Visit visit) => {
    'version': _version,
    'id': visit.id,
    'createdAt': visit.createdAt.toIso8601String(),
    'shopName': visit.shopName,
    'outcome': visit.outcome,
    'note': visit.note,
    'syncStatus': _statusCodes[visit.syncStatus]!,
  };

  static Visit fromJson(Object? json) {
    if (json
        case {
          'version': int version,
          'id': String id,
          'createdAt': String timestamp,
          'shopName': String shopName,
          'outcome': String outcome,
          'syncStatus': String statusCode,
        }
        when version == _version) {
      final note = (json as Map)['note'];
      final createdAt = DateTime.tryParse(timestamp);
      if (createdAt == null ||
          !createdAt.isUtc ||
          createdAt.toIso8601String() != timestamp) {
        throw const FormatException(
          'Expected a canonical UTC visit timestamp.',
        );
      }
      if (note != null && note is! String) {
        throw const FormatException('Expected a string or null visit note.');
      }
      final status = _statusCodes.entries
          .firstWhere(
            (entry) => entry.value == statusCode,
            orElse: () =>
                throw const FormatException('Unknown visit sync status.'),
          )
          .key;
      return Visit(
        id: id,
        createdAt: createdAt,
        shopName: shopName,
        outcome: outcome,
        note: note as String?,
        syncStatus: status,
      );
    }
    throw const FormatException('Invalid or unsupported visit record.');
  }
}

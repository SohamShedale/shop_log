import 'package:shop_log/features/visits/domain/entities/visit.dart';

enum VisitDeliveryResult { accepted, unavailable }

abstract interface class VisitSyncAdapter {
  /// Attempts delivery using the visit's existing ID as the idempotency key.
  Future<VisitDeliveryResult> send(Visit visit);
}

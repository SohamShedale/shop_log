import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

abstract interface class VisitSyncAdapter {
  /// Attempts delivery using the visit's existing ID as the idempotency key.
  Future<VisitDeliveryResult> send(Visit visit);
}

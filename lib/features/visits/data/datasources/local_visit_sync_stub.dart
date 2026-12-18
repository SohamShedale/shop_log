import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/data/datasources/visit_sync_adapter.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

/// Simulates a temporary outage on the first send of each ID per instance.
final class LocalVisitSyncStub implements VisitSyncAdapter {
  final Set<String> _attemptedIds = {};

  @override
  Future<VisitDeliveryResult> send(Visit visit) async {
    if (_attemptedIds.add(visit.id)) return VisitDeliveryResult.unavailable;
    return VisitDeliveryResult.accepted;
  }
}

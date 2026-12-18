import 'package:flutter_test/flutter_test.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/data/datasources/local_visit_sync_stub.dart';
import 'package:shop_log/features/visits/data/datasources/visit_sync_adapter.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';

void main() {
  test(
    'first delivery fails independently per ID and retries succeed',
    () async {
      final VisitSyncAdapter adapter = LocalVisitSyncStub();
      Visit visit(String id) => Visit(
        id: id,
        createdAt: DateTime.utc(2026),
        shopName: 'Market',
        outcome: 'Open',
      );

      expect(await adapter.send(visit('a')), VisitDeliveryResult.unavailable);
      expect(await adapter.send(visit('b')), VisitDeliveryResult.unavailable);
      expect(await adapter.send(visit('a')), VisitDeliveryResult.accepted);
      expect(await adapter.send(visit('a')), VisitDeliveryResult.accepted);
      expect(await adapter.send(visit('b')), VisitDeliveryResult.accepted);
    },
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';

class _Repository extends Mock implements LocalVisitRepository {}

void main() {
  final repository = _Repository();
  final midnight = DateTime(2026, 12, 18);
  final tomorrow = DateTime(2026, 12, 19);
  final today = GetTodayVisits(repository, now: () => midnight);
  Visit visit(String id, DateTime date, VisitSyncStatus status) => Visit(
    id: id,
    createdAt: date,
    shopName: 'Market',
    outcome: 'Open',
    syncStatus: status,
  );

  test(
    'uses local midnight boundaries and sorts all sync states newest first',
    () async {
      const tick = Duration(microseconds: 1);
      final records = List<Visit>.unmodifiable([
        visit('start', midnight, VisitSyncStatus.synced),
        visit('next', tomorrow, VisitSyncStatus.pending),
        visit('end', tomorrow.subtract(tick), VisitSyncStatus.failed),
        visit('previous', midnight.subtract(tick), VisitSyncStatus.failed),
        visit('noon', DateTime(2026, 12, 18, 12), VisitSyncStatus.pending),
      ]);
      when(repository.readVisits).thenAnswer((_) async => records);
      expect((await today()).map((v) => v.id), ['end', 'noon', 'start']);
    },
  );

  test('returns an empty list when only older records exist', () async {
    when(repository.readVisits).thenAnswer(
      (_) async => [
        visit('old', DateTime(2025, 12, 18), VisitSyncStatus.pending),
      ],
    );
    expect(await today(), isEmpty);
  });
}

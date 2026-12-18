import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';

final class GetTodayVisits {
  const GetTodayVisits(this._repository, {this._now = DateTime.now});

  final LocalVisitRepository _repository;
  final DateTime Function() _now;

  Stream<void> get changes => _repository.visitChanges;

  Future<List<Visit>> call() async {
    final visits = await _repository.readVisits();
    final today = _now().toLocal();
    final matches = visits.where((visit) {
      final date = visit.createdAt.toLocal();
      return date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
    }).toList();
    return matches..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

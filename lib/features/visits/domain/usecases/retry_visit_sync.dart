import 'package:shop_log/features/visits/domain/repositories/visit_repository.dart';

final class RetryVisitSync {
  const RetryVisitSync(this._repository);

  final VisitRepository _repository;

  Future<void> call() => _repository.retryUnsyncedVisits();
}

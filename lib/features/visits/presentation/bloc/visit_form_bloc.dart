import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/usecases/log_visit.dart';

final class VisitFormSubmitted {
  const VisitFormSubmitted({
    required this.shopName,
    required this.outcome,
    this.note,
    this.photoPath,
  });

  final String shopName;
  final String outcome;
  final String? note;
  final String? photoPath;
}

final class VisitFormBloc extends Bloc<VisitFormSubmitted, VisitFormState> {
  VisitFormBloc(this._logVisit) : super(VisitFormState.initial) {
    on<VisitFormSubmitted>(_submit);
  }

  final LogVisit _logVisit;

  Future<void> _submit(
    VisitFormSubmitted event,
    Emitter<VisitFormState> emit,
  ) async {
    if (state == VisitFormState.saving || state == VisitFormState.saved) return;
    emit(VisitFormState.saving);
    try {
      await _logVisit(
        shopName: event.shopName,
        outcome: event.outcome,
        note: event.note,
        photoPath: event.photoPath,
      );
      emit(VisitFormState.saved);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VisitFormState.failure);
    }
  }
}

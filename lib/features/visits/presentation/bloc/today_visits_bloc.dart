import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_log/core/constants/app_enums.dart';
import 'package:shop_log/features/visits/domain/entities/visit.dart';
import 'package:shop_log/features/visits/domain/usecases/get_today_visits.dart';
import 'package:shop_log/features/visits/domain/usecases/retry_visit_sync.dart';

sealed class TodayVisitsEvent {
  const TodayVisitsEvent();
}

final class TodayVisitsRequested extends TodayVisitsEvent {
  const TodayVisitsRequested();
}

final class TodayVisitsRefreshed extends TodayVisitsEvent {
  const TodayVisitsRefreshed();
}

final class TodayVisitsRetryRequested extends TodayVisitsEvent {
  const TodayVisitsRetryRequested();
}

sealed class TodayVisitsState {
  const TodayVisitsState();
}

final class TodayVisitsLoading extends TodayVisitsState {
  const TodayVisitsLoading();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TodayVisitsLoading;

  @override
  int get hashCode => (TodayVisitsLoading).hashCode;
}

final class TodayVisitsEmpty extends TodayVisitsState {
  const TodayVisitsEmpty();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TodayVisitsEmpty;

  @override
  int get hashCode => (TodayVisitsEmpty).hashCode;
}

final class TodayVisitsData extends TodayVisitsState {
  const TodayVisitsData(this.visits, {this.retrying = false});

  final List<Visit> visits;
  final bool retrying;

  bool get hasUnsynced =>
      visits.any((visit) => visit.syncStatus != VisitSyncStatus.synced);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TodayVisitsData ||
        other.retrying != retrying ||
        other.visits.length != visits.length) {
      return false;
    }
    for (var i = 0; i < visits.length; i++) {
      if (visits[i] != other.visits[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(retrying, Object.hashAll(visits));
}

final class TodayVisitsFailure extends TodayVisitsState {
  const TodayVisitsFailure();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TodayVisitsFailure;

  @override
  int get hashCode => (TodayVisitsFailure).hashCode;
}

final class TodayVisitsBloc extends Bloc<TodayVisitsEvent, TodayVisitsState> {
  TodayVisitsBloc(this._getTodayVisits, this._retryVisitSync)
    : super(const TodayVisitsLoading()) {
    on<TodayVisitsRequested>(_load);
    on<TodayVisitsRefreshed>(_refresh);
    on<TodayVisitsRetryRequested>(_retry);
    _changesSubscription = _getTodayVisits.changes.listen(
      (_) => add(const TodayVisitsRefreshed()),
    );
  }

  final GetTodayVisits _getTodayVisits;
  final RetryVisitSync _retryVisitSync;
  late final StreamSubscription<void> _changesSubscription;

  Future<void> _load(
    TodayVisitsRequested event,
    Emitter<TodayVisitsState> emit,
  ) async {
    if (state is! TodayVisitsLoading) {
      emit(const TodayVisitsLoading());
    }
    await _emitVisits(emit);
  }

  Future<void> _refresh(
    TodayVisitsRefreshed event,
    Emitter<TodayVisitsState> emit,
  ) {
    final retrying = switch (state) {
      TodayVisitsData(:final retrying) => retrying,
      _ => false,
    };
    return _emitVisits(emit, retrying: retrying);
  }

  Future<void> _retry(
    TodayVisitsRetryRequested event,
    Emitter<TodayVisitsState> emit,
  ) async {
    final current = state;
    if (current is! TodayVisitsData || current.retrying) return;
    emit(TodayVisitsData(current.visits, retrying: true));
    try {
      await _retryVisitSync();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
    await _emitVisits(emit);
  }

  Future<void> _emitVisits(
    Emitter<TodayVisitsState> emit, {
    bool retrying = false,
  }) async {
    try {
      final visits = await _getTodayVisits();
      emit(
        visits.isEmpty
            ? const TodayVisitsEmpty()
            : TodayVisitsData(List.unmodifiable(visits), retrying: retrying),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const TodayVisitsFailure());
    }
  }

  @override
  Future<void> close() async {
    await _changesSubscription.cancel();
    return super.close();
  }
}

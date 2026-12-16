import 'dart:async';

import 'package:daya_light/core/constants/app_constants.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/alerts/data/alerts_repository.dart';
import 'package:daya_light/features/dashboard/data/dashboard_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AlertsState extends Equatable {
  const AlertsState({
    this.isLoading = false,
    this.alerts = const [],
    this.errorMessage,
    this.lastPollIso,
  });

  final bool isLoading;
  final List<ActivityLogEntity> alerts;
  final String? errorMessage;
  final String? lastPollIso;

  AlertsState copyWith({
    bool? isLoading,
    List<ActivityLogEntity>? alerts,
    String? errorMessage,
    String? lastPollIso,
    bool clearError = false,
  }) {
    return AlertsState(
      isLoading: isLoading ?? this.isLoading,
      alerts: alerts ?? this.alerts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastPollIso: lastPollIso ?? this.lastPollIso,
    );
  }

  @override
  List<Object?> get props => [isLoading, alerts, errorMessage, lastPollIso];
}

class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(this._repository) : super(const AlertsState());

  final AlertsRepository _repository;
  Timer? _pollTimer;

  void startPolling() {
    if (_pollTimer != null) return;
    loadAlerts();
    _pollTimer = Timer.periodic(
      AppConstants.alertPollInterval,
      (_) => pollNewAlerts(),
    );
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> loadAlerts() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final nowIso = LocalDateTimeUtils.nowApiString();
      final list = await _repository.getMissingAlerts();
      emit(state.copyWith(
        isLoading: false,
        alerts: list,
        lastPollIso: nowIso,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to load missing item alerts.',
      ));
    }
  }

  Future<void> pollNewAlerts() async {
    final since = state.lastPollIso;
    try {
      final nowIso = LocalDateTimeUtils.nowApiString();
      final incoming = await _repository.getMissingAlerts(sinceIsoLocal: since);
      if (incoming.isEmpty) {
        emit(state.copyWith(lastPollIso: nowIso));
        return;
      }
      final existingIds = state.alerts.map((a) => a.id).toSet();
      final merged = [
        ...incoming.where((a) => !existingIds.contains(a.id)),
        ...state.alerts,
      ];
      emit(state.copyWith(
        alerts: merged,
        lastPollIso: nowIso,
        clearError: true,
      ));
    } catch (_) {
      // Quietly ignore background poll failures to avoid interrupting operators.
    }
  }

  @override
  Future<void> close() async {
    stopPolling();
    return super.close();
  }
}

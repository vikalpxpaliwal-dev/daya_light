import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/features/dashboard/data/dashboard_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.summary);

  final DashboardSummaryEntity summary;

  @override
  List<Object?> get props => [summary];
}

class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardInitial());

  final DashboardRepository _repository;

  Future<void> load() async {
    emit(const DashboardLoading());
    try {
      final summary = await _repository.getSummary();
      emit(DashboardLoaded(summary));
    } on AppException catch (e) {
      emit(DashboardError(e.message));
    } catch (_) {
      emit(const DashboardError('Could not load dashboard overview.'));
    }
  }
}

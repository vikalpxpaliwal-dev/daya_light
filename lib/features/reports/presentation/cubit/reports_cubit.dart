import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/features/reports/data/reports_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReportsState extends Equatable {
  const ReportsState({
    this.isLoadingSingle = false,
    this.isLoadingBulk = false,
    this.singleReports = const [],
    this.bulkReports = const [],
    this.singleError,
    this.bulkError,
  });

  final bool isLoadingSingle;
  final bool isLoadingBulk;
  final List<ScanReportSummaryEntity> singleReports;
  final List<ScanReportSummaryEntity> bulkReports;
  final String? singleError;
  final String? bulkError;

  ReportsState copyWith({
    bool? isLoadingSingle,
    bool? isLoadingBulk,
    List<ScanReportSummaryEntity>? singleReports,
    List<ScanReportSummaryEntity>? bulkReports,
    String? singleError,
    String? bulkError,
    bool clearSingleError = false,
    bool clearBulkError = false,
  }) {
    return ReportsState(
      isLoadingSingle: isLoadingSingle ?? this.isLoadingSingle,
      isLoadingBulk: isLoadingBulk ?? this.isLoadingBulk,
      singleReports: singleReports ?? this.singleReports,
      bulkReports: bulkReports ?? this.bulkReports,
      singleError: clearSingleError ? null : (singleError ?? this.singleError),
      bulkError: clearBulkError ? null : (bulkError ?? this.bulkError),
    );
  }

  @override
  List<Object?> get props => [
        isLoadingSingle,
        isLoadingBulk,
        singleReports,
        bulkReports,
        singleError,
        bulkError,
      ];
}

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(this._repository) : super(const ReportsState());

  final ReportsRepository _repository;

  Future<void> loadAll({
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
  }) async {
    await Future.wait([
      loadSingle(
        location: location,
        performedBy: performedBy,
        from: from,
        to: to,
      ),
      loadBulk(
        location: location,
        performedBy: performedBy,
        from: from,
        to: to,
      ),
    ]);
  }

  Future<void> loadSingle({
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
  }) async {
    emit(state.copyWith(isLoadingSingle: true, clearSingleError: true));
    try {
      final list = await _repository.getSingleReports(
        location: location,
        performedBy: performedBy,
        from: from,
        to: to,
      );
      emit(state.copyWith(isLoadingSingle: false, singleReports: list));
    } on AppException catch (e) {
      emit(state.copyWith(isLoadingSingle: false, singleError: e.message));
    } catch (_) {
      emit(state.copyWith(
        isLoadingSingle: false,
        singleError: 'Could not load single scan reports.',
      ));
    }
  }

  Future<void> loadBulk({
    String? location,
    String? performedBy,
    DateTime? from,
    DateTime? to,
  }) async {
    emit(state.copyWith(isLoadingBulk: true, clearBulkError: true));
    try {
      final list = await _repository.getBulkReports(
        location: location,
        performedBy: performedBy,
        from: from,
        to: to,
      );
      emit(state.copyWith(isLoadingBulk: false, bulkReports: list));
    } on AppException catch (e) {
      emit(state.copyWith(isLoadingBulk: false, bulkError: e.message));
    } catch (_) {
      emit(state.copyWith(
        isLoadingBulk: false,
        bulkError: 'Could not load bulk verification reports.',
      ));
    }
  }
}

import 'dart:async';

import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SingleScanState extends Equatable {
  const SingleScanState({
    this.isScanning = false,
    this.isProcessing = false,
    this.results = const [],
    this.errorMessage,
    this.lastLocation,
  });

  final bool isScanning;
  final bool isProcessing;
  final List<ScanLogResultEntity> results;
  final String? errorMessage;
  final String? lastLocation;

  SingleScanState copyWith({
    bool? isScanning,
    bool? isProcessing,
    List<ScanLogResultEntity>? results,
    String? errorMessage,
    String? lastLocation,
    bool clearError = false,
  }) {
    return SingleScanState(
      isScanning: isScanning ?? this.isScanning,
      isProcessing: isProcessing ?? this.isProcessing,
      results: results ?? this.results,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastLocation: lastLocation ?? this.lastLocation,
    );
  }

  @override
  List<Object?> get props => [
        isScanning,
        isProcessing,
        results,
        errorMessage,
        lastLocation,
      ];
}

class SingleScanCubit extends Cubit<SingleScanState> {
  SingleScanCubit({
    required this._inventoryRepository,
    required this._rfidCubit,
  })  : super(const SingleScanState());

  final InventoryRepository _inventoryRepository;
  final RfidCubit _rfidCubit;

  StreamSubscription<RfidTagEvent>? _tagSub;
  StreamSubscription<void>? _triggerSub;
  final Set<String> _seenEpcs = <String>{};
  final Set<String> _inFlightEpcs = <String>{};
  String? _activeLocation;

  void attachTriggerListener(String? location) {
    _activeLocation = location;
    _triggerSub?.cancel();
    _triggerSub = _rfidCubit.hardwareTriggerStream.listen((_) {
      if (state.isScanning) {
        stopScanning();
      } else {
        startScanning(location: _activeLocation);
      }
    });
  }

  Future<void> startScanning({String? location}) async {
    _activeLocation = location;
    if (state.isScanning) return;

    emit(state.copyWith(clearError: true, lastLocation: location));
    final started = await _rfidCubit.startReading();
    if (!started) {
      emit(state.copyWith(
        isScanning: false,
        errorMessage: _rfidCubit.state.errorMessage ??
            'Could not start the RFID reader.',
      ));
      return;
    }

    await _tagSub?.cancel();
    _tagSub = _rfidCubit.tagStream.listen(_handleTagEvent);
    emit(state.copyWith(isScanning: true, clearError: true));
  }

  Future<void> stopScanning() async {
    await _tagSub?.cancel();
    _tagSub = null;
    await _rfidCubit.stopReading();
    emit(state.copyWith(isScanning: false));
  }

  /// Processes a single normalized EPC read exactly once per scan session.
  /// Never retries `scan-log` automatically because each call creates a report.
  Future<void> processManualOrReadEpc(String rawEpc, {String? location}) async {
    final epc = EpcUtils.normalize(rawEpc);
    if (!EpcUtils.isValid(epc)) return;
    if (_seenEpcs.contains(epc) || _inFlightEpcs.contains(epc)) return;

    _seenEpcs.add(epc);
    _inFlightEpcs.add(epc);
    emit(state.copyWith(isProcessing: true, clearError: true));

    try {
      final result = await _inventoryRepository.logSingleScan(
        epc: epc,
        location: location ?? _activeLocation,
        scannedAt: LocalDateTimeUtils.nowApiString(),
      );

      // Mandatory contract rule: UNKNOWN tags show NOTHING (no card, row, message, or count).
      if (!result.isUnknown) {
        final updated = [result, ...state.results];
        emit(state.copyWith(results: updated, isProcessing: false));
      } else {
        emit(state.copyWith(isProcessing: false));
      }
    } on AppException catch (e) {
      // Allow operator to try scanning this EPC again if network was down.
      _seenEpcs.remove(epc);
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: e.message,
      ));
    } catch (_) {
      _seenEpcs.remove(epc);
      emit(state.copyWith(
        isProcessing: false,
        errorMessage: 'Unable to log scan. Please check your connection.',
      ));
    } finally {
      _inFlightEpcs.remove(epc);
    }
  }

  void _handleTagEvent(RfidTagEvent event) {
    processManualOrReadEpc(event.epc, location: _activeLocation);
  }

  void clearSession() {
    _seenEpcs.clear();
    _inFlightEpcs.clear();
    emit(const SingleScanState());
  }

  @override
  Future<void> close() async {
    await _tagSub?.cancel();
    await _triggerSub?.cancel();
    if (state.isScanning) {
      await _rfidCubit.stopReading();
    }
    return super.close();
  }
}

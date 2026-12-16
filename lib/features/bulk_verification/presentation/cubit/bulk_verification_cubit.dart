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

enum BulkVerificationPhase {
  initial,
  loadingLocations,
  scanning,
  submitting,
  results,
  error,
}

class BulkVerificationState extends Equatable {
  const BulkVerificationState({
    this.phase = BulkVerificationPhase.initial,
    this.locations = const [],
    this.selectedLocation,
    this.collectedEpcs = const [],
    this.elapsedSeconds = 0,
    this.result,
    this.errorMessage,
  });

  final BulkVerificationPhase phase;
  final List<LocationEntity> locations;
  final String? selectedLocation;
  final List<String> collectedEpcs;
  final int elapsedSeconds;
  final ScanVerifyResultEntity? result;
  final String? errorMessage;

  BulkVerificationState copyWith({
    BulkVerificationPhase? phase,
    List<LocationEntity>? locations,
    String? selectedLocation,
    List<String>? collectedEpcs,
    int? elapsedSeconds,
    ScanVerifyResultEntity? result,
    String? errorMessage,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return BulkVerificationState(
      phase: phase ?? this.phase,
      locations: locations ?? this.locations,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      collectedEpcs: collectedEpcs ?? this.collectedEpcs,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        phase,
        locations,
        selectedLocation,
        collectedEpcs,
        elapsedSeconds,
        result,
        errorMessage,
      ];
}

class BulkVerificationCubit extends Cubit<BulkVerificationState> {
  BulkVerificationCubit({
    required this._inventoryRepository,
    required this._rfidCubit,
  })  : super(const BulkVerificationState());

  final InventoryRepository _inventoryRepository;
  final RfidCubit _rfidCubit;

  StreamSubscription<RfidTagEvent>? _tagSub;
  StreamSubscription<void>? _triggerSub;
  Timer? _timer;
  final Set<String> _uniqueEpcs = <String>{};

  Future<void> loadLocations({
    required bool isAdmin,
    String? assignedLocation,
  }) async {
    emit(state.copyWith(
      phase: BulkVerificationPhase.loadingLocations,
      clearError: true,
    ));

    try {
      final locations = await _inventoryRepository.getLocations();
      String? defaultLocation = assignedLocation;
      if (isAdmin &&
          (defaultLocation == null || defaultLocation.isEmpty) &&
          locations.isNotEmpty) {
        defaultLocation = locations.first.name;
      } else if (!isAdmin && assignedLocation != null) {
        defaultLocation = assignedLocation;
      }

      emit(state.copyWith(
        phase: BulkVerificationPhase.initial,
        locations: locations,
        selectedLocation: defaultLocation,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        selectedLocation: assignedLocation,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        selectedLocation: assignedLocation,
        errorMessage: 'Unable to load warehouse locations.',
      ));
    }

    _triggerSub?.cancel();
    _triggerSub = _rfidCubit.hardwareTriggerStream.listen((_) {
      if (state.phase == BulkVerificationPhase.scanning) {
        finishAndSubmit();
      } else if (state.phase == BulkVerificationPhase.initial) {
        startScanning();
      }
    });
  }

  void selectLocation(String location) {
    emit(state.copyWith(selectedLocation: location, clearError: true));
  }

  Future<void> startScanning() async {
    final location = state.selectedLocation;
    if (location == null || location.trim().isEmpty) {
      emit(state.copyWith(
        errorMessage: 'Please select a warehouse location first.',
      ));
      return;
    }

    final started = await _rfidCubit.startReading();
    if (!started) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        errorMessage: _rfidCubit.state.errorMessage ??
            'Could not start the RFID reader.',
      ));
      return;
    }

    _uniqueEpcs.clear();
    emit(state.copyWith(
      phase: BulkVerificationPhase.scanning,
      collectedEpcs: const [],
      elapsedSeconds: 0,
      clearError: true,
      clearResult: true,
    ));

    await _tagSub?.cancel();
    _tagSub = _rfidCubit.tagStream.listen((event) {
      addEpc(event.epc);
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      emit(state.copyWith(elapsedSeconds: state.elapsedSeconds + 1));
    });
  }

  void addEpc(String rawEpc) {
    final epc = EpcUtils.normalize(rawEpc);
    if (!EpcUtils.isValid(epc)) return;
    if (_uniqueEpcs.add(epc)) {
      emit(state.copyWith(collectedEpcs: _uniqueEpcs.toList(growable: false)));
    }
  }

  /// Stops continuous reading and submits unique EPCs ONCE.
  /// Never automatically retries `scan-verify` because each call creates a report.
  /// Never modifies item stock status.
  Future<void> finishAndSubmit() async {
    if (state.phase == BulkVerificationPhase.submitting) return;

    await _stopReaderAndTimer();

    final location = state.selectedLocation;
    if (location == null || location.trim().isEmpty) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        errorMessage: 'Warehouse location is missing.',
      ));
      return;
    }

    emit(state.copyWith(
      phase: BulkVerificationPhase.submitting,
      clearError: true,
    ));

    try {
      final result = await _inventoryRepository.verifyLocation(
        location: location,
        scannedEpcs: state.collectedEpcs,
        scannedAt: LocalDateTimeUtils.nowApiString(),
        durationSeconds: state.elapsedSeconds,
      );
      emit(state.copyWith(
        phase: BulkVerificationPhase.results,
        result: result,
      ));
    } on AppException catch (e) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        phase: BulkVerificationPhase.error,
        errorMessage: 'Verification failed. Please try again.',
      ));
    }
  }

  void reset() {
    _uniqueEpcs.clear();
    emit(state.copyWith(
      phase: BulkVerificationPhase.initial,
      collectedEpcs: const [],
      elapsedSeconds: 0,
      clearResult: true,
      clearError: true,
    ));
  }

  Future<void> _stopReaderAndTimer() async {
    _timer?.cancel();
    _timer = null;
    await _tagSub?.cancel();
    _tagSub = null;
    await _rfidCubit.stopReading();
  }

  @override
  Future<void> close() async {
    await _triggerSub?.cancel();
    await _stopReaderAndTimer();
    return super.close();
  }
}

import 'dart:async';

import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/core/utils/local_date_time_utils.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_cubit.dart';
import 'package:daya_light/features/stock_management/data/repositories/offline_sync_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum StockPhase { initial, lookingUp, itemLoaded, updating, success, queuedOffline, failure }

class StockManagementState extends Equatable {
  const StockManagementState({
    this.phase = StockPhase.initial,
    this.isListeningForTag = false,
    this.item,
    this.message,
  });

  final StockPhase phase;
  final bool isListeningForTag;
  final InventoryItemEntity? item;
  final String? message;

  StockManagementState copyWith({
    StockPhase? phase,
    bool? isListeningForTag,
    InventoryItemEntity? item,
    String? message,
    bool clearItem = false,
    bool clearMessage = false,
  }) {
    return StockManagementState(
      phase: phase ?? this.phase,
      isListeningForTag: isListeningForTag ?? this.isListeningForTag,
      item: clearItem ? null : (item ?? this.item),
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [phase, isListeningForTag, item, message];
}

class StockManagementCubit extends Cubit<StockManagementState> {
  StockManagementCubit({
    required this._inventoryRepository,
    required this._offlineSyncRepository,
    required this._rfidCubit,
  })  : super(const StockManagementState());

  final InventoryRepository _inventoryRepository;
  final OfflineSyncRepository _offlineSyncRepository;
  final RfidCubit _rfidCubit;
  StreamSubscription<RfidTagEvent>? _tagSub;

  Future<void> startTagScan() async {
    final started = await _rfidCubit.startReading();
    if (!started) {
      emit(state.copyWith(
        phase: StockPhase.failure,
        message: _rfidCubit.state.errorMessage ??
            'Could not start the RFID reader.',
      ));
      return;
    }
    emit(state.copyWith(isListeningForTag: true, clearMessage: true));
    await _tagSub?.cancel();
    _tagSub = _rfidCubit.tagStream.listen((event) async {
      await stopTagScan();
      await lookupEpc(event.epc);
    });
  }

  Future<void> stopTagScan() async {
    await _tagSub?.cancel();
    _tagSub = null;
    await _rfidCubit.stopReading();
    emit(state.copyWith(isListeningForTag: false));
  }

  Future<void> lookupEpc(String rawEpc) async {
    final epc = EpcUtils.normalize(rawEpc);
    if (!EpcUtils.isValid(epc)) {
      emit(state.copyWith(
        phase: StockPhase.failure,
        message: 'Enter a valid hexadecimal EPC code.',
      ));
      return;
    }

    emit(state.copyWith(
      phase: StockPhase.lookingUp,
      clearMessage: true,
      clearItem: true,
    ));

    try {
      final item = await _inventoryRepository.getByEpc(epc);
      if (item == null) {
        // Per backend rules: unregistered tags show nothing in scan screens.
        emit(state.copyWith(
          phase: StockPhase.initial,
          clearItem: true,
        ));
        return;
      }
      emit(state.copyWith(phase: StockPhase.itemLoaded, item: item));
    } on AppException catch (e) {
      emit(state.copyWith(phase: StockPhase.failure, message: e.message));
    } catch (_) {
      emit(state.copyWith(
        phase: StockPhase.failure,
        message: 'Could not look up this item.',
      ));
    }
  }

  Future<void> updateStatus({
    required String epc,
    required String status, // IN | OUT | MISSING
    String? location,
    String? notes,
  }) async {
    if (state.phase == StockPhase.updating) return;

    final normalizedEpc = EpcUtils.normalize(epc);
    final scannedAt = LocalDateTimeUtils.nowApiString();
    emit(state.copyWith(phase: StockPhase.updating, clearMessage: true));

    try {
      final response = await _inventoryRepository.syncEvents([
        SyncEventPayload(
          epc: normalizedEpc,
          status: status.toUpperCase(),
          location: location,
          scannedAt: scannedAt,
          notes: notes,
        ),
      ]);

      final result = response.results.isNotEmpty ? response.results.first : null;
      if (result != null && result.success) {
        emit(state.copyWith(
          phase: StockPhase.success,
          item: result.item ?? state.item,
          message: 'Status updated to ${status.toUpperCase()}.',
        ));
      } else {
        emit(state.copyWith(
          phase: StockPhase.failure,
          message: result?.message ?? 'Could not update item status.',
        ));
      }
    } on NetworkException {
      // Save locally so the change is never lost while offline.
      await _offlineSyncRepository.enqueueEvent(
        epc: normalizedEpc,
        status: status,
        location: location,
        scannedAt: scannedAt,
        notes: notes,
      );
      emit(state.copyWith(
        phase: StockPhase.queuedOffline,
        message:
            'No connection to server. Update saved offline and will sync when back online.',
      ));
    } on AppException catch (e) {
      emit(state.copyWith(phase: StockPhase.failure, message: e.message));
    } catch (_) {
      emit(state.copyWith(
        phase: StockPhase.failure,
        message: 'Unable to update item status right now.',
      ));
    }
  }

  void clear() {
    emit(const StockManagementState());
  }

  @override
  Future<void> close() async {
    await _tagSub?.cancel();
    if (state.isListeningForTag) {
      await _rfidCubit.stopReading();
    }
    return super.close();
  }
}

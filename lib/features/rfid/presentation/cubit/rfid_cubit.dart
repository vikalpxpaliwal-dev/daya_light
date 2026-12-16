import 'dart:async';

import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_connection_state.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';
import 'package:daya_light/features/rfid/domain/repositories/rfid_reader_repository.dart';
import 'package:daya_light/features/rfid/presentation/cubit/rfid_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RfidCubit extends Cubit<RfidState> {
  RfidCubit(this._repository)
      : super(RfidState(status: _repository.currentState)) {
    _stateSub = _repository.connectionState.listen((status) {
      emit(
        state.copyWith(
          status: status,
          errorMessage: status == RfidConnectionStatus.error
              ? _repository.lastErrorMessage
              : null,
          clearError: status != RfidConnectionStatus.error,
        ),
      );
    });
  }

  final RfidReaderRepository _repository;
  StreamSubscription<RfidConnectionStatus>? _stateSub;

  Stream<RfidTagEvent> get tagStream => _repository.readEvents;
  Stream<void> get hardwareTriggerStream => _repository.hardwareTriggerEvents;

  Future<bool> connect() async {
    try {
      await _repository.connect();
      return true;
    } on RfidException catch (e) {
      emit(state.copyWith(
        status: RfidConnectionStatus.error,
        errorMessage: e.message,
      ));
      return false;
    }
  }

  Future<void> disconnect() async {
    await _repository.disconnect();
  }

  Future<bool> startReading() async {
    if (!state.isConnected) {
      final ok = await connect();
      if (!ok) return false;
    }
    try {
      await _repository.startReading();
      return true;
    } on RfidException catch (e) {
      emit(state.copyWith(errorMessage: e.message));
      return false;
    }
  }

  Future<void> stopReading() async {
    await _repository.stopReading();
  }

  @override
  Future<void> close() async {
    await _stateSub?.cancel();
    return super.close();
  }
}

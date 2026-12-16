import 'dart:async';

import 'package:daya_light/core/constants/app_constants.dart';
import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_connection_state.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';
import 'package:daya_light/features/rfid/domain/repositories/rfid_reader_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Production implementation communicating with the native Android UHR2 SDK
/// via MethodChannel and EventChannels.
class Uhr2RfidReaderRepository implements RfidReaderRepository {
  Uhr2RfidReaderRepository() {
    if (!_isSupportedPlatform) {
      _lastError =
          'UHR2 RFID reader is only available on the Android handheld device.';
      return;
    }

    _stateSub = _subscribeChannel(
      _stateChannel,
      _onNativeState,
      onError: (Object err) {
        if (err is MissingPluginException) {
          _lastError =
              'Native UHR2 RFID plugin not loaded. Stop and run a full rebuild.';
          _emitState(RfidConnectionStatus.error);
          return;
        }
        _lastError = 'RFID reader status unavailable.';
        _emitState(RfidConnectionStatus.error);
      },
    );

    _eventsSub = _subscribeChannel(
      _eventsChannel,
      _onNativeTagEvent,
      onError: (Object err) {},
    );

    _triggerSub = _subscribeChannel(
      _triggerChannel,
      (_) => _triggerController.add(null),
      onError: (Object err) {},
    );
  }

  static bool get _isSupportedPlatform =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  StreamSubscription<dynamic>? _subscribeChannel(
    EventChannel channel,
    void Function(dynamic) onData, {
    required void Function(Object) onError,
  }) {
    try {
      return channel.receiveBroadcastStream().listen(
            onData,
            onError: onError,
            cancelOnError: false,
          );
    } catch (err) {
      onError(err);
      return null;
    }
  }

  static const MethodChannel _methodChannel = MethodChannel(
    AppConstants.rfidMethodChannel,
  );
  static const EventChannel _eventsChannel = EventChannel(
    AppConstants.rfidEventsChannel,
  );
  static const EventChannel _stateChannel = EventChannel(
    AppConstants.rfidStateChannel,
  );
  static const EventChannel _triggerChannel = EventChannel(
    AppConstants.rfidTriggerChannel,
  );

  final _tagController = StreamController<RfidTagEvent>.broadcast();
  final _stateController = StreamController<RfidConnectionStatus>.broadcast();
  final _triggerController = StreamController<void>.broadcast();

  StreamSubscription<dynamic>? _stateSub;
  StreamSubscription<dynamic>? _eventsSub;
  StreamSubscription<dynamic>? _triggerSub;

  RfidConnectionStatus _currentState = RfidConnectionStatus.disconnected;
  String? _lastError;

  @override
  RfidConnectionStatus get currentState => _currentState;

  @override
  String? get lastErrorMessage => _lastError;

  @override
  Stream<RfidTagEvent> get readEvents => _tagController.stream;

  @override
  Stream<RfidConnectionStatus> get connectionState => _stateController.stream;

  @override
  Stream<void> get hardwareTriggerEvents => _triggerController.stream;

  @override
  Future<void> connect() async {
    _lastError = null;
    _emitState(RfidConnectionStatus.connecting);
    try {
      await _methodChannel.invokeMethod<bool>('connect');
      _emitState(RfidConnectionStatus.connected);
    } on PlatformException catch (e) {
      _lastError = e.message ?? 'Could not connect to the RFID reader.';
      _emitState(RfidConnectionStatus.error);
      throw RfidException(message: _lastError!, code: e.code);
    } on MissingPluginException {
      _lastError =
          'UHR2 RFID reader is only available on the Android handheld device.';
      _emitState(RfidConnectionStatus.error);
      throw RfidException(message: _lastError!, code: 'UNSUPPORTED_PLATFORM');
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      await _methodChannel.invokeMethod<bool>('disconnect');
    } on PlatformException {
      // Handled gracefully; state transitions remain consistent.
    } on MissingPluginException {
      // No-op on non-Android platforms.
    } finally {
      _emitState(RfidConnectionStatus.disconnected);
    }
  }

  @override
  Future<void> startReading() async {
    _lastError = null;
    try {
      await _methodChannel.invokeMethod<bool>('startReading');
      _emitState(RfidConnectionStatus.reading);
    } on PlatformException catch (e) {
      _lastError = e.message ?? 'Could not start RFID scanning.';
      _emitState(RfidConnectionStatus.connected);
      throw RfidException(message: _lastError!, code: e.code);
    } on MissingPluginException {
      _lastError =
          'UHR2 RFID reader is only available on the Android handheld device.';
      throw RfidException(message: _lastError!, code: 'UNSUPPORTED_PLATFORM');
    }
  }

  @override
  Future<void> stopReading() async {
    if (_currentState == RfidConnectionStatus.reading) {
      _emitState(RfidConnectionStatus.stopping);
    }
    try {
      await _methodChannel.invokeMethod<bool>('stopReading');
    } on PlatformException {
      // Handled gracefully; state transitions remain consistent.
    } on MissingPluginException {
      // No-op on non-Android platforms.
    } finally {
      if (_currentState.isConnected) {
        _emitState(RfidConnectionStatus.connected);
      }
    }
  }

  void _onNativeTagEvent(dynamic raw) {
    if (raw is! Map) return;
    final rawEpc = raw['epc']?.toString() ?? '';
    final normalized = EpcUtils.normalize(rawEpc);
    if (!EpcUtils.isValid(normalized)) return;

    final tid = raw['tid']?.toString();
    final rssi = (raw['rssi'] as num?)?.toInt();
    final antId = (raw['antId'] as num?)?.toInt();
    final tsMs = (raw['timestamp'] as num?)?.toInt();

    _tagController.add(
      RfidTagEvent(
        epc: normalized,
        tid: (tid != null && tid.isNotEmpty) ? EpcUtils.normalize(tid) : null,
        rssi: rssi,
        antId: antId,
        timestamp: tsMs != null
            ? DateTime.fromMillisecondsSinceEpoch(tsMs)
            : DateTime.now(),
      ),
    );
  }

  void _onNativeState(dynamic raw) {
    if (raw is! Map) return;
    final stateStr = raw['state']?.toString().toLowerCase() ?? '';
    final message = raw['message']?.toString();
    if (message != null && message.isNotEmpty) {
      _lastError = message;
    }

    switch (stateStr) {
      case 'connecting':
        _emitState(RfidConnectionStatus.connecting);
        break;
      case 'connected':
        _emitState(RfidConnectionStatus.connected);
        break;
      case 'reading':
        _emitState(RfidConnectionStatus.reading);
        break;
      case 'stopping':
        _emitState(RfidConnectionStatus.stopping);
        break;
      case 'error':
        _emitState(RfidConnectionStatus.error);
        break;
      case 'disconnected':
      default:
        _emitState(RfidConnectionStatus.disconnected);
        break;
    }
  }

  void _emitState(RfidConnectionStatus next) {
    _currentState = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  @override
  Future<void> dispose() async {
    await _stateSub?.cancel();
    await _eventsSub?.cancel();
    await _triggerSub?.cancel();
    await _tagController.close();
    await _stateController.close();
    await _triggerController.close();
  }
}

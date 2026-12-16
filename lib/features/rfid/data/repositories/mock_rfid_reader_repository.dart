import 'dart:async';

import 'package:daya_light/core/utils/epc_utils.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_connection_state.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';
import 'package:daya_light/features/rfid/domain/repositories/rfid_reader_repository.dart';

/// Isolated mock implementation strictly for development/testing when
/// `--dart-define=USE_MOCK_RFID=true` or in automated tests.
/// Never silently substituted in production builds.
class MockRfidReaderRepository implements RfidReaderRepository {
  MockRfidReaderRepository({List<String>? sampleEpcs})
      : _sampleEpcs = sampleEpcs ??
            const [
              'E28011700000020F1A2B0001',
              'E28011700000020F1A2B0002',
              'E28011700000020F1A2B0003',
              'E200FFFF00000000000000AA', // unregistered EPC for testing ignore rule
            ];

  final List<String> _sampleEpcs;
  final _tagController = StreamController<RfidTagEvent>.broadcast();
  final _stateController = StreamController<RfidConnectionStatus>.broadcast();
  final _triggerController = StreamController<void>.broadcast();

  RfidConnectionStatus _currentState = RfidConnectionStatus.disconnected;
  String? _lastError;
  Timer? _emitTimer;
  int _cursor = 0;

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
    _emitState(RfidConnectionStatus.connecting);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _emitState(RfidConnectionStatus.connected);
  }

  @override
  Future<void> disconnect() async {
    _emitTimer?.cancel();
    _emitTimer = null;
    _emitState(RfidConnectionStatus.disconnected);
  }

  @override
  Future<void> startReading() async {
    if (!_currentState.isConnected) {
      await connect();
    }
    _emitState(RfidConnectionStatus.reading);
    _emitTimer?.cancel();
    _emitTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (_sampleEpcs.isEmpty) return;
      final epc = EpcUtils.normalize(_sampleEpcs[_cursor % _sampleEpcs.length]);
      _cursor++;
      _tagController.add(
        RfidTagEvent(
          epc: epc,
          rssi: -48,
          antId: 1,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  @override
  Future<void> stopReading() async {
    _emitTimer?.cancel();
    _emitTimer = null;
    if (_currentState.isConnected) {
      _emitState(RfidConnectionStatus.connected);
    }
  }

  void simulateTag(String rawEpc) {
    final epc = EpcUtils.normalize(rawEpc);
    if (!EpcUtils.isValid(epc)) return;
    _tagController.add(
      RfidTagEvent(epc: epc, rssi: -45, antId: 1, timestamp: DateTime.now()),
    );
  }

  void _emitState(RfidConnectionStatus next) {
    _currentState = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  @override
  Future<void> dispose() async {
    _emitTimer?.cancel();
    await _tagController.close();
    await _stateController.close();
    await _triggerController.close();
  }
}

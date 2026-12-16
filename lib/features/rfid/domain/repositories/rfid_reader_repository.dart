import 'package:daya_light/features/rfid/domain/entities/rfid_connection_state.dart';
import 'package:daya_light/features/rfid/domain/entities/rfid_tag_event.dart';

abstract class RfidReaderRepository {
  Future<void> connect();
  Future<void> disconnect();
  Future<void> startReading();
  Future<void> stopReading();

  Stream<RfidTagEvent> get readEvents;
  Stream<RfidConnectionStatus> get connectionState;
  Stream<void> get hardwareTriggerEvents;

  RfidConnectionStatus get currentState;
  String? get lastErrorMessage;

  Future<void> dispose();
}

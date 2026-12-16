import 'package:equatable/equatable.dart';

class RfidTagEvent extends Equatable {
  const RfidTagEvent({
    required this.epc,
    this.tid,
    this.rssi,
    this.antId,
    required this.timestamp,
  });

  final String epc;
  final String? tid;
  final int? rssi;
  final int? antId;
  final DateTime timestamp;

  @override
  List<Object?> get props => [epc, tid, rssi, antId, timestamp];
}

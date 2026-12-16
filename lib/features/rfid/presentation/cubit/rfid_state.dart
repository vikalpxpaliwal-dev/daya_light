import 'package:daya_light/features/rfid/domain/entities/rfid_connection_state.dart';
import 'package:equatable/equatable.dart';

class RfidState extends Equatable {
  const RfidState({
    this.status = RfidConnectionStatus.disconnected,
    this.errorMessage,
  });

  final RfidConnectionStatus status;
  final String? errorMessage;

  bool get isConnected => status.isConnected;
  bool get isReading => status == RfidConnectionStatus.reading;

  RfidState copyWith({
    RfidConnectionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RfidState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}

enum RfidConnectionStatus {
  disconnected,
  connecting,
  connected,
  reading,
  stopping,
  error;

  bool get isConnected =>
      this == RfidConnectionStatus.connected ||
      this == RfidConnectionStatus.reading ||
      this == RfidConnectionStatus.stopping;

  String get label {
    switch (this) {
      case RfidConnectionStatus.disconnected:
        return 'Reader Off';
      case RfidConnectionStatus.connecting:
        return 'Connecting...';
      case RfidConnectionStatus.connected:
        return 'Reader Ready';
      case RfidConnectionStatus.reading:
        return 'Scanning...';
      case RfidConnectionStatus.stopping:
        return 'Stopping...';
      case RfidConnectionStatus.error:
        return 'Reader Error';
    }
  }
}

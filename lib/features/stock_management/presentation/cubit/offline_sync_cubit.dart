import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:daya_light/features/stock_management/data/repositories/offline_sync_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum OfflineSyncStatus { idle, pending, syncing, partialSuccess, completed, failed }

class OfflineSyncState extends Equatable {
  const OfflineSyncState({
    this.status = OfflineSyncStatus.idle,
    this.pendingCount = 0,
    this.isOnline = true,
    this.lastMessage,
  });

  final OfflineSyncStatus status;
  final int pendingCount;
  final bool isOnline;
  final String? lastMessage;

  OfflineSyncState copyWith({
    OfflineSyncStatus? status,
    int? pendingCount,
    bool? isOnline,
    String? lastMessage,
    bool clearMessage = false,
  }) {
    return OfflineSyncState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      isOnline: isOnline ?? this.isOnline,
      lastMessage: clearMessage ? null : (lastMessage ?? this.lastMessage),
    );
  }

  @override
  List<Object?> get props => [status, pendingCount, isOnline, lastMessage];
}

class OfflineSyncCubit extends Cubit<OfflineSyncState> {
  OfflineSyncCubit({
    required this._syncRepository,
    required this._connectivity,
  })  : super(const OfflineSyncState()) {
    _countSub = _syncRepository.watchPendingCount().listen((count) {
      final nextStatus = state.status == OfflineSyncStatus.syncing
          ? OfflineSyncStatus.syncing
          : (count > 0 ? OfflineSyncStatus.pending : OfflineSyncStatus.idle);
      emit(state.copyWith(pendingCount: count, status: nextStatus));
    });

    _connectivitySub = _connectivity.onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      final wasOffline = !state.isOnline;
      emit(state.copyWith(isOnline: online));
      if (online && wasOffline && state.pendingCount > 0) {
        syncNow();
      }
    });

    _initConnectivity();
  }

  final OfflineSyncRepository _syncRepository;
  final Connectivity _connectivity;
  StreamSubscription<int>? _countSub;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isSyncing = false;

  Future<void> _initConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    final online = results.any((r) => r != ConnectivityResult.none);
    final count = await _syncRepository.getPendingCount();
    emit(state.copyWith(
      isOnline: online,
      pendingCount: count,
      status: count > 0 ? OfflineSyncStatus.pending : OfflineSyncStatus.idle,
    ));
  }

  Future<OfflineSyncSummary?> syncNow() async {
    if (_isSyncing) return null;
    _isSyncing = true;
    emit(state.copyWith(status: OfflineSyncStatus.syncing, clearMessage: true));

    try {
      final summary = await _syncRepository.syncPendingEvents();
      if (summary.totalAttempted == 0) {
        emit(state.copyWith(
          status: OfflineSyncStatus.idle,
          lastMessage: 'No pending changes to sync.',
        ));
      } else if (summary.isCompleteSuccess) {
        emit(state.copyWith(
          status: OfflineSyncStatus.completed,
          lastMessage: 'Synced ${summary.succeeded} item update(s).',
        ));
      } else if (summary.isPartialSuccess) {
        emit(state.copyWith(
          status: OfflineSyncStatus.partialSuccess,
          lastMessage:
              'Synced ${summary.succeeded}, ${summary.failed} failed and kept in queue.',
        ));
      } else {
        emit(state.copyWith(
          status: OfflineSyncStatus.failed,
          lastMessage: summary.errorMessage ??
              'Could not sync ${summary.failed} update(s).',
        ));
      }
      return summary;
    } finally {
      _isSyncing = false;
    }
  }

  @override
  Future<void> close() async {
    await _countSub?.cancel();
    await _connectivitySub?.cancel();
    return super.close();
  }
}

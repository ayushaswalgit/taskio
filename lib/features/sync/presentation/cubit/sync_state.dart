import 'package:equatable/equatable.dart';

enum SyncStatus {
  idle,
  syncing,
  success,
  failed,
  noInternet;

  // Backwards compatibility aliases
  static const SyncStatus initial = SyncStatus.idle;
  static const SyncStatus inProgress = SyncStatus.syncing;
  static const SyncStatus failure = SyncStatus.failed;
}

class SyncState extends Equatable {
  final SyncStatus status;
  final String errorMessage;
  final int retryCount;
  final DateTime? lastSyncedAt;

  const SyncState({
    this.status = SyncStatus.idle,
    this.errorMessage = '',
    this.retryCount = 0,
    this.lastSyncedAt,
  });

  bool get isSyncing => status == SyncStatus.syncing;
  bool get isOffline => status == SyncStatus.noInternet;

  SyncState copyWith({
    SyncStatus? status,
    String? errorMessage,
    int? retryCount,
    DateTime? lastSyncedAt,
  }) {
    return SyncState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, retryCount, lastSyncedAt];
}

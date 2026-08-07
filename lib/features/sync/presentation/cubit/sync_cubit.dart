import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/network_info_service.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../services/sync_service.dart';
import 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> with WidgetsBindingObserver {
  final SyncService _syncService;
  final NetworkInfoService _networkInfoService;
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<bool>? _networkSubscription;
  AuthCubit? _authCubit;
  Timer? _retryTimer;

  static const int maxRetries = 3;

  SyncCubit({
    required SyncService syncService,
    required NetworkInfoService networkInfoService,
    AuthCubit? authCubit,
  })  : _syncService = syncService,
        _networkInfoService = networkInfoService,
        super(const SyncState()) {
    _initNetworkListener();
    if (authCubit != null) {
      listenToAuth(authCubit);
    }
    WidgetsBinding.instance.addObserver(this);
  }

  void _initNetworkListener() {
    _networkSubscription = _networkInfoService.onConnectivityChanged.listen((isConnected) {
      if (isConnected) {
        // Automatically sync when connectivity transitions from offline -> online
        if (_authCubit?.state.isAuthenticated ?? true) {
          triggerSync();
        }
      } else {
        emit(state.copyWith(status: SyncStatus.noInternet));
      }
    });
  }

  void listenToAuth(AuthCubit authCubit) {
    _authCubit = authCubit;
    _authSubscription?.cancel();
    _authSubscription = authCubit.stream.listen((authState) {
      if (authState.isAuthenticated) {
        triggerSync();
      }
    });

    if (authCubit.state.isAuthenticated) {
      triggerSync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Automatically sync when app resumes from background
      _networkInfoService.checkConnectivity().then((isConnected) {
        if (isConnected && (_authCubit?.state.isAuthenticated ?? true)) {
          triggerSync();
        }
      });
    }
  }

  Future<void> syncData() => triggerSync();

  Future<void> triggerSync() async {
    // 1. Sync Lock Guard: Prevent concurrent or duplicate synchronization
    if (_syncService.isSyncing || state.isSyncing) return;

    // 2. Connectivity Check
    final isOnline = await _networkInfoService.checkConnectivity();
    if (!isOnline) {
      emit(state.copyWith(status: SyncStatus.noInternet));
      return;
    }

    emit(state.copyWith(status: SyncStatus.syncing));

    try {
      await _syncService.performSynchronization();
      _retryTimer?.cancel();
      emit(
        state.copyWith(
          status: SyncStatus.success,
          errorMessage: '',
          retryCount: 0,
          lastSyncedAt: DateTime.now(),
        ),
      );
    } catch (e) {
      final currentRetry = state.retryCount;
      emit(
        state.copyWith(
          status: SyncStatus.failed,
          errorMessage: e.toString(),
        ),
      );

      // 3. Retry Policy: Retry with exponential delay up to maxRetries
      if (currentRetry < maxRetries) {
        final nextRetry = currentRetry + 1;
        emit(state.copyWith(retryCount: nextRetry));
        final delaySeconds = 2 * nextRetry;
        _retryTimer?.cancel();
        _retryTimer = Timer(Duration(seconds: delaySeconds), () {
          triggerSync();
        });
      }
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    _networkSubscription?.cancel();
    _retryTimer?.cancel();
    return super.close();
  }
}

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../services/sync_service.dart';
import 'sync_state.dart';

class SyncCubit extends Cubit<SyncState> {
  final SyncService _syncService;
  StreamSubscription<AuthState>? _authSubscription;

  SyncCubit({
    required SyncService syncService,
    AuthCubit? authCubit,
  })  : _syncService = syncService,
        super(const SyncState()) {
    if (authCubit != null) {
      listenToAuth(authCubit);
    }
  }

  void listenToAuth(AuthCubit authCubit) {
    _authSubscription?.cancel();
    _authSubscription = authCubit.stream.listen((authState) {
      if (authState.isAuthenticated && !state.isSyncing) {
        syncData();
      }
    });

    // Also check initial state if already authenticated upon cubit creation
    if (authCubit.state.isAuthenticated && !state.isSyncing) {
      syncData();
    }
  }

  Future<void> syncData() async {
    if (_syncService.isSyncing) return;

    emit(state.copyWith(status: SyncStatus.inProgress));
    try {
      await _syncService.performSynchronization();
      emit(state.copyWith(status: SyncStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: SyncStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}

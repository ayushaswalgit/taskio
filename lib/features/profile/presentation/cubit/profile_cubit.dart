import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../user/domain/entities/user_entity.dart';
import '../../../user/domain/usecases/get_cached_user_use_case.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({required GetCachedUserUseCase getCachedUserUseCase})
      : _getCachedUserUseCase = getCachedUserUseCase,
        super(const ProfileState());

  final GetCachedUserUseCase _getCachedUserUseCase;

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final user = await _getCachedUserUseCase() ??
          const UserEntity(id: '', name: 'Guest', email: '');
      emit(state.copyWith(status: ProfileStatus.success, user: user));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.error, errorMessage: e.toString()));
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_users_use_case.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit({required GetUsersUseCase getUsersUseCase})
      : _getUsersUseCase = getUsersUseCase,
        super(const UserState());

  final GetUsersUseCase _getUsersUseCase;

  Future<void> fetchUsers() async {
    emit(state.copyWith(status: UserStatus.loading, errorMessage: ''));
    try {
      final users = await _getUsersUseCase();
      emit(state.copyWith(status: UserStatus.success, users: users));
    } catch (e) {
      emit(state.copyWith(status: UserStatus.error, errorMessage: e.toString()));
    }
  }
}

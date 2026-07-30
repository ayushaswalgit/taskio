import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/image_picker_util.dart';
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
      emit(state.copyWith(
          status: ProfileStatus.error, errorMessage: e.toString()));
    }
  }

  void clear() {
    emit(const ProfileState(
      status: ProfileStatus.initial,
      user: UserEntity(id: '', name: 'Guest', email: ''),
    ));
  }


  void removeImage (){


    emit(state.copyWith(clearSelectedImage: true, ));

  }

  Future<void> pickProfileImage(ImageSource source) async {
    final file = await ImagePickerUtil.pickImage(source);
    if (file == null) return;



    emit(
      state.copyWith(
          selectedProfileImage:  file
      ),
    );
  }

  Future<void> updateProfile({
    required String name,
  }) async {
    emit(state.copyWith(status: ProfileStatus.loading));

    try {
      emit(state.copyWith(status: ProfileStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: ProfileStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}

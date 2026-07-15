import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import '../../../user/domain/entities/user_entity.dart';

enum ProfileStatus { initial, loading, success, error }

class ProfileState extends Equatable {
  const ProfileState(
      {this.status = ProfileStatus.initial,
      this.user = const UserEntity(id: '', name: 'Guest', email: ''),
      this.errorMessage = '',
      this.selectedProfileImage});

  final ProfileStatus status;
  final UserEntity user;
  final String errorMessage;
  final XFile? selectedProfileImage;

  ProfileState copyWith(
      {ProfileStatus? status,
      UserEntity? user,
      String? errorMessage,
      XFile? selectedProfileImage,

      bool clearSelectedImage = false,
      }) {
    return ProfileState(
        status: status ?? this.status,
        user: user ?? this.user,
        errorMessage: errorMessage ?? this.errorMessage,
        selectedProfileImage:
        clearSelectedImage
            ? null
            : selectedProfileImage ?? this.selectedProfileImage);
  }

  @override
  List<Object?> get props => [status, user, errorMessage ,  selectedProfileImage?.path, ];
}

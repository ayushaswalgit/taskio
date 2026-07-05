import 'package:equatable/equatable.dart';

import '../../../user/domain/entities/user_entity.dart';

enum ProfileStatus { initial, loading, success, error }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user = const UserEntity(id: '', name: 'Guest', email: ''),
    this.errorMessage = '',
  });

  final ProfileStatus status;
  final UserEntity user;
  final String errorMessage;

  ProfileState copyWith({
    ProfileStatus? status,
    UserEntity? user,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}

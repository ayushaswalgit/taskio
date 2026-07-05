import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';

enum UserStatus { initial, loading, success, error }

class UserState extends Equatable {
  const UserState({
    this.status = UserStatus.initial,
    this.users = const [],
    this.errorMessage = '',
  });

  final UserStatus status;
  final List<UserEntity> users;
  final String errorMessage;

  bool get isLoading => status == UserStatus.loading;

  UserState copyWith({
    UserStatus? status,
    List<UserEntity>? users,
    String? errorMessage,
  }) {
    return UserState(
      status: status ?? this.status,
      users: users ?? this.users,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, users, errorMessage];
}

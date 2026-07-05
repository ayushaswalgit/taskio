import 'package:equatable/equatable.dart';

enum AuthStatus { checking, authenticated, unauthenticated, loading, error }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.checking,
    this.errorMessage = '',
  });

  final AuthStatus status;
  final String errorMessage;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isChecking => status == AuthStatus.checking;
  bool get isLoading => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}

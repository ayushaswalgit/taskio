import '../../../user/domain/entities/user_entity.dart';
import '../entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  });

  Future<bool> hasActiveSession();

  Future<void> logout();
  UserEntity? getCurrentUser();
}

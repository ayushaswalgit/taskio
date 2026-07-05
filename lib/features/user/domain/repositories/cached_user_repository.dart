import '../entities/user_entity.dart';

abstract class CachedUserRepository {
  Future<UserEntity?> getCachedUser();

  Future<void> saveUser({
    required String id,
    required String name,
    required String email,
    String profileImageUrl = '',
    String role = '',
  });

  Future<void> clearUser();
}

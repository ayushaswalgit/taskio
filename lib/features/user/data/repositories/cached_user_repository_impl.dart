import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/cached_user_repository.dart';
import '../datasource/user_local_data_source.dart';
import '../models/user_model.dart';

class CachedUserRepositoryImpl implements CachedUserRepository {
  CachedUserRepositoryImpl({required UserLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  final UserLocalDataSource _localDataSource;

  @override
  Future<UserEntity?> getCachedUser() async {
    return _localDataSource.getUser()?.toEntity();
  }

  @override
  Future<void> saveUser({
    required String id,
    required String name,
    required String email,
    String profileImageUrl = '',
    String role = '',
  }) async {
    await _localDataSource.saveUser(
      UserModel(
        id: id,
        name: name,
        email: email,
        profileImageUrl: profileImageUrl,
        role: role,
      ),
    );
  }

  @override
  Future<void> clearUser() => _localDataSource.clearUser();
}

import '../entities/user_entity.dart';
import '../repositories/cached_user_repository.dart';

class GetCachedUserUseCase {
  const GetCachedUserUseCase(this._repository);

  final CachedUserRepository _repository;

  Future<UserEntity?> call() => _repository.getCachedUser();
}

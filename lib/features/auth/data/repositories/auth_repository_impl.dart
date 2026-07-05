import 'package:dio/dio.dart';

import '../../../user/data/datasource/user_local_data_source.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../../user/domain/repositories/cached_user_repository.dart';
import '../datasource/auth_local_data_source.dart';
import '../datasource/auth_remote_data_source.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/entities/auth_session.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required CachedUserRepository cachedUserRepository,
    required UserLocalDataSource userLocalDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _cachedUserRepository = cachedUserRepository,
        _userLocalDataSource = userLocalDataSource;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final CachedUserRepository _cachedUserRepository;
  final UserLocalDataSource _userLocalDataSource;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remoteDataSource.login(email: email, password: password);
      await _localDataSource.saveToken(model.token);
      await _cachedUserRepository.saveUser(
        id: model.user.id,
        name: model.user.name,
        email: model.user.email,
        profileImageUrl: model.user.profileImageUrl,
        role: model.user.role,
      );
      return model.toEntity();
    } on DioException catch (e) {
      throw Exception(
        (e.response?.data as Map<String, dynamic>?)?['message']?.toString() ??
            'Login failed.',
      );
    }
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remoteDataSource.register(
        name: name,
        email: email,
        password: password,
      );
      await _localDataSource.saveToken(model.token);
      await _cachedUserRepository.saveUser(
        id: model.user.id,
        name: model.user.name.isNotEmpty ? model.user.name : name,
        email: model.user.email.isNotEmpty ? model.user.email : email,
        profileImageUrl: model.user.profileImageUrl,
        role: model.user.role,
      );
      return model.toEntity();
    } on DioException catch (e) {
      throw Exception(
        (e.response?.data as Map<String, dynamic>?)?['message']?.toString() ??
            'Register failed.',
      );
    }
  }

  @override
  Future<bool> hasActiveSession() async {
    final token = await _localDataSource.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    await _localDataSource.clearToken();
    await _cachedUserRepository.clearUser();
  }

  @override
  UserEntity? getCurrentUser() => _userLocalDataSource.getUser()?.toEntity();
}

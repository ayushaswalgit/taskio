import 'package:dio/dio.dart';

import '../datasource/user_remote_data_source.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  UserRepositoryImpl({required UserRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final UserRemoteDataSource _remoteDataSource;

  @override
  Future<List<UserEntity>> fetchUsers() async {
    try {
      final rawUsers = await _remoteDataSource.fetchUsers();
      return rawUsers
          .map(UserModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
    } on DioException catch (e) {
      throw Exception(
        (e.response?.data as Map<String, dynamic>?)?['message']?.toString() ??
            'Failed to fetch users.',
      );
    }
  }
}

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Empty login response.');
    }
    return AuthResponseModel.fromJson(data);
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.register,
      data: {'name': name, 'email': email, 'password': password},
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Empty register response.');
    }
    return AuthResponseModel.fromJson(data);
  }
}

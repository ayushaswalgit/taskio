import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';

class UserRemoteDataSource {
  UserRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    final response = await _dio.get(ApiConstants.users);
    final data = response.data;
    if (data is! List) {
      throw Exception('Unexpected users response format.');
    }
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  Future<List<Map<String, dynamic>>> fetchUsersById(int userid) async {
    final response = await _dio.get('${ApiConstants.users}/userid');
    final data = response.data;
    if (data is! List) {
      throw Exception('Unexpected users response format.');
    }
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }
}

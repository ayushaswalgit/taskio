import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/api_response_parser.dart';

class MasterRemoteDataSource {
  MasterRemoteDataSource({
    required Dio dio,
  }) : _dio = dio;

  final Dio _dio;

  Future<List<Map<String, dynamic>>> getPriorities() async {
    final response = await _dio.get(
      ApiConstants.priorities,
    );

    return ApiResponseParser.parseList(response.data);
  }

  Future<List<Map<String, dynamic>>> getTaskStatuses() async {
    final response = await _dio.get(
      ApiConstants.taskStatuses,
    );

    return ApiResponseParser.parseList(response.data);
  }
}
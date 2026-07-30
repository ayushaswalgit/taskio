import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/api_response_parser.dart';

class GoalRemoteDataSource {
  GoalRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Map<String, dynamic>> createGoal({
    required String title,
    String? description,
    required String color,
    String? clientUuid,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.goals,
      data: _buildBody(
        title: title,
        description: description,
        color: color,
        clientUuid: clientUuid,
      ),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<List<Map<String, dynamic>>> getGoals() async {
    final response = await _dio.get(ApiConstants.goals);
    return ApiResponseParser.parseList(response.data);
  }

  Future<Map<String, dynamic>> getGoalById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.goalById(id));
    return ApiResponseParser.parseObject(response.data);
  }

  Future<Map<String, dynamic>> updateGoal(
    int id, {
    String? title,
    String? description,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.goalById(id),
      data: _buildBody(title: title, description: description),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<void> deleteGoal(int id) async {
    await _dio.delete(ApiConstants.goalById(id));
  }

  Future<Map<String, dynamic>> toggleGoalCompletion(int id) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.goalToggle(id),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Map<String, dynamic> _buildBody({
    String? title,
    String? description,
    String? color,
    String? clientUuid,
  }) {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (color != null) body['color'] = color;
    if (clientUuid != null) body['clientUuid'] = clientUuid;
    return body;
  }
}

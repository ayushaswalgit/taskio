import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/api_response_parser.dart';

class SubtaskRemoteDataSource {
  SubtaskRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Map<String, dynamic>> createSubtask({
    required String title,
    required int taskId,
    bool isCompleted = false,
    String? clientUuid,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.subtasks,
      data: {
        'title': title,
        'taskId': taskId,
        'isCompleted': isCompleted,
        if (clientUuid != null && clientUuid.isNotEmpty) 'clientUuid': clientUuid,
      },
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<List<Map<String, dynamic>>> getSubtasks() async {
    final response = await _dio.get(ApiConstants.subtasks);
    return ApiResponseParser.parseList(response.data);
  }

  Future<List<Map<String, dynamic>>> getSubtasksByTask(int taskId) async {
    final response = await _dio.get(ApiConstants.subtasksByTask(taskId));
    return ApiResponseParser.parseList(response.data);
  }

  Future<Map<String, dynamic>> updateSubtask(
    int id, {
    String? title,
    bool? isCompleted,
  }) async {
    final data = <String, dynamic>{};
    if (title != null) data['title'] = title;
    if (isCompleted != null) data['isCompleted'] = isCompleted;

    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.subtaskById(id),
      data: data,
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<void> deleteSubtask(int id) async {
    await _dio.delete(ApiConstants.subtaskById(id));
  }
}

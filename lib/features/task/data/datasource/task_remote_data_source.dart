import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/api_response_parser.dart';

class TaskRemoteDataSource {
  TaskRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Map<String, dynamic>> createTask({
    required String title,
    String? description,
    int? goalId,
    required int priorityId,
    String? clientUuid,
    DateTime? dueDate,
    String? recurrenceType,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.tasks,
      data: _buildBody(
        title: title,
        description: description,
        goalId: goalId,
        priorityId: priorityId,
        clientUuid: clientUuid,
        dueDate: dueDate,
        recurrenceType: recurrenceType,
      ),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<List<Map<String, dynamic>>> getTasksByGoal(int goalId) async {
    final response = await _dio.get(ApiConstants.tasksByGoal(goalId));
    return ApiResponseParser.parseList(response.data);
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final response = await _dio.get(ApiConstants.tasks);
    return ApiResponseParser.parseList(response.data);
  }

  Future<Map<String, dynamic>> getTaskById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.taskById(id));
    return ApiResponseParser.parseObject(response.data);
  }

  Future<Map<String, dynamic>> updateTask(
    int id, {
    String? title,
    String? description,
    int? goalId,
    int? priorityId,
    Object? dueDate = _undefined,
    String? recurrenceType,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.taskById(id),
      data: _buildBody(
        title: title,
        description: description,
        goalId: goalId,
        priorityId: priorityId,
        dueDate: dueDate,
        recurrenceType: recurrenceType,
      ),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Future<void> deleteTask(int id) async {
    await _dio.delete(ApiConstants.taskById(id));
  }

  Future<Map<String, dynamic>> toggleTaskCompletion(int id) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.taskToggle(id),
    );
    return ApiResponseParser.parseObject(response.data);
  }

  Map<String, dynamic> _buildBody({
    String? title,
    String? description,
    int? goalId,
    int? priorityId,
    String? clientUuid,
    Object? dueDate = _undefined,
    String? recurrenceType,
  }) {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (goalId != null) body['goalId'] = goalId;
    if (priorityId != null) body['priorityId'] = priorityId;
    if (clientUuid != null) body['clientUuid'] = clientUuid;
    if (dueDate != _undefined) {
      body['dueDate'] = (dueDate as DateTime?)?.toIso8601String();
    }
    if (recurrenceType != null) body['recurrenceType'] = recurrenceType;
    return body;
  }

  static const _undefined = Object();
}

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';

class VideoRemoteDataSource {
  VideoRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;
  static const Duration _receiveTimeout = Duration(minutes: 10);

  Future<Map<String, dynamic>> generateVideo(List<String> images) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.generateVideo,
      data: <String, dynamic>{'image': images},
      options: Options(
        receiveTimeout: _receiveTimeout,
        sendTimeout: const Duration(seconds: 60),
      ),
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Empty response from server.');
    }
    return data;
  }
}

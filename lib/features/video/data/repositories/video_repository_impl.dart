import 'package:dio/dio.dart';

import '../datasource/video_remote_data_source.dart';
import '../../domain/repositories/video_repository.dart';

class VideoRepositoryImpl implements VideoRepository {
  VideoRepositoryImpl({required VideoRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final VideoRemoteDataSource _remoteDataSource;

  @override
  Future<String> generateVideo(List<String> images) async {
    try {
      final data = await _remoteDataSource.generateVideo(images);
      final url = data['videoUrl'];
      if (url is String && url.isNotEmpty) {
        return url;
      }
      throw Exception('videoUrl missing in response.');
    } on DioException catch (e) {
      throw Exception(_mapDioException(e));
    }
  }

  String _mapDioException(DioException e) {
    final raw = e.response?.data;
    if (raw is Map<String, dynamic>) {
      final msg = raw['message'];
      if (msg is String && msg.isNotEmpty) return msg;
      if (msg is List) {
        return msg.map((dynamic x) => x.toString()).join(', ');
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      case DioExceptionType.badResponse:
        return 'Video generation failed (${e.response?.statusCode ?? ''}).';
      default:
        break;
    }

    return e.message?.isNotEmpty == true ? e.message! : 'Video generation failed.';
  }
}

import 'dart:io';

import 'package:dio/dio.dart';

import '../datasource/upload_remote_data_source.dart';
import '../../domain/repositories/upload_repository.dart';

class UploadRepositoryImpl implements UploadRepository {
  UploadRepositoryImpl({required UploadRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final UploadRemoteDataSource _remoteDataSource;

  @override
  Future<List<String>> uploadImage(List<File> files) async {
    try {
      final data = await _remoteDataSource.uploadImage(files);
      final url = data['urls'] ?? data['imageUrl'] ?? data['secure_url'];
      if (url is List) {
        return url.map((e) => e.toString()).toList();
      }
      throw Exception('Upload succeeded but URL is missing.');
    } on DioException catch (e) {
      throw Exception(_mapDioException(e, badResponseMessage: 'Image upload failed.'));
    }
  }

  @override
  Future<String> generateCaption(String imageUrl) async {
    try {
      final data = await _remoteDataSource.generateCaption(imageUrl);
      final caption = data['caption'];
      if (caption is String && caption.isNotEmpty) {
        return caption;
      }
      throw Exception('Caption is missing from response.');
    } on DioException catch (e) {
      throw Exception(_mapDioException(e, badResponseMessage: 'Caption generation failed.'));
    }
  }

  String _mapDioException(
    DioException e, {
    String badResponseMessage = 'Request failed.',
  }) {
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
        return badResponseMessage;
      default:
        break;
    }

    return e.message?.isNotEmpty == true ? e.message! : badResponseMessage;
  }
}

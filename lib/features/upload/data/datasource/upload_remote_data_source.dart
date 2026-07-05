import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';

class UploadRemoteDataSource {
  UploadRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Map<String, dynamic>> uploadImage(List<File> files) async {
    final multipartFiles = await Future.wait(
      files.map((file) async {
        final fileName = file.path.split(RegExp(r'[/\\]')).last;
        return MultipartFile.fromFile(file.path, filename: fileName);
      }),
    );

    final formData = FormData.fromMap({'file': multipartFiles});
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.uploadImage,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Upload response is empty.');
    }
    return data;
  }

  Future<Map<String, dynamic>> generateCaption(String imageUrl) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.generateCaption,
      data: <String, dynamic>{'image': imageUrl},
    );
    final data = response.data;
    if (data == null) {
      throw Exception('Caption response is empty.');
    }
    return data;
  }
}

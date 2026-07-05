import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient({required SecureStorageService storage})
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            responseType: ResponseType.json,
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(AuthInterceptor(storage: storage));
  }

  final Dio dio;
}

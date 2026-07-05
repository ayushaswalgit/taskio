import 'package:dio/dio.dart';

class DioExceptionMapper {
  DioExceptionMapper._();

  static String map(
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

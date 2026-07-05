class ApiResponseParser {
  ApiResponseParser._();

  static List<Map<String, dynamic>> parseList(dynamic data) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    if (data is Map<String, dynamic>) {
      for (final key in ['data', 'goals', 'tasks', 'items', 'results']) {
        final value = data[key];
        if (value is List) {
          return value.whereType<Map<String, dynamic>>().toList(growable: false);
        }
      }
    }
    throw Exception('Unexpected list response format.');
  }

  static Map<String, dynamic> parseObject(dynamic data) {
    if (data is Map<String, dynamic>) {
      for (final key in ['data', 'goal', 'task']) {
        final value = data[key];
        if (value is Map<String, dynamic>) {
          return value;
        }
      }
      if (data.containsKey('id') || data.containsKey('title')) {
        return data;
      }
    }
    throw Exception('Unexpected object response format.');
  }
}

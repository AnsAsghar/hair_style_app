import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../config/env_config.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();

  // Add interceptors for logging
  if (EnvConfig.debugMode) {
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      requestHeader: false,
      responseHeader: false,
    ));
  }

  // Add interceptor to handle OpenAI API calls
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      if (options.path.contains('openai') ||
          options.baseUrl.contains('openai')) {
        options.headers['Authorization'] = 'Bearer ${EnvConfig.openAiApiKey}';
        // DO NOT set Content-Type for multipart/form-data - let Dio handle it
        // DO NOT set global application/json for Images API
        options.headers.remove('Content-Type');
      }
      handler.next(options);
    },
    onError: (error, handler) {
      // Log detailed error info for debugging
      if (error.response != null) {
        print('API Error: ${error.response?.statusCode}');
        print('Error Data: ${error.response?.data}');
      }
      handler.next(error);
    },
  ));

  return dio;
});

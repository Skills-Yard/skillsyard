import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../utils/platform_header.dart';
import 'auth_header_interceptor.dart';
import 'refresh_token_interceptor.dart';

class ApiClient {
  ApiClient._();

  // Dev backend tunnel — ngrok URLs rotate, update this when it changes.
  static const String baseUrl = 'https://api.skillsyard.com/api';

  static final Dio instance = _create();

  static Dio _create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'x-client-platform': clientPlatformHeader,
        },
      ),
    );
    dio.interceptors.addAll([
      AuthHeaderInterceptor(),
      RefreshTokenInterceptor(dio),
      if (kDebugMode)
        LogInterceptor(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
        ),
    ]);
    return dio;
  }
}

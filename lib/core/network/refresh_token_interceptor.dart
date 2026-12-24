import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';
import '../utils/platform_header.dart';
import 'api_client.dart';
import 'api_endpoints.dart';

/// On a 401 from a request that carried an access token, exchanges the
/// stored refresh token for a new access/refresh pair and retries the
/// original request once — mirrors eezit's refresh-token interceptor.
///
/// The refresh call itself goes through a bare, interceptor-free Dio so it
/// can never recurse back into this interceptor.
class RefreshTokenInterceptor extends QueuedInterceptor {
  RefreshTokenInterceptor(this._dio);

  final Dio _dio;

  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: ApiClient.baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'x-client-platform': clientPlatformHeader,
      },
    ),
  );

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final isUnauthorized = err.response?.statusCode == 401;
    final hadAccessToken = err.requestOptions.headers['Authorization'] != null;

    if (!isUnauthorized || !hadAccessToken) {
      return handler.next(err);
    }

    try {
      final refreshToken = await SecureStorageService.readRefreshToken();
      if (refreshToken == null) {
        await SecureStorageService.clearTokens();
        return handler.next(err);
      }

      final response = await _refreshDio.post(
        ApiEndpoints.refreshToken,
        data: {'refreshToken': refreshToken},
      );
      final data = (response.data['data'] ?? response.data) as Map<String, dynamic>;
      final newAccessToken = data['accessToken'] as String;
      final newRefreshToken = data['refreshToken'] as String?;

      await SecureStorageService.saveAccessToken(newAccessToken);
      if (newRefreshToken != null) {
        await SecureStorageService.saveRefreshToken(newRefreshToken);
      }

      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await _dio.fetch(retryOptions);
      return handler.resolve(retryResponse);
    } catch (_) {
      await SecureStorageService.clearTokens();
      return handler.next(err);
    }
  }
}

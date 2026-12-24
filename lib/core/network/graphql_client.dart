import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_exception.dart';

/// Thin GraphQL-over-HTTP helper — the backend's `/graphql` endpoint lives
/// outside the `/api` REST tree, so this posts to its own absolute URL
/// rather than going through [ApiClient.baseUrl].
class GraphqlClient {
  GraphqlClient._();

  static const String _url = 'https://api.skillsyard.com/graphql';

  static Future<Map<String, dynamic>> query(String query) async {
    try {
      final response = await ApiClient.instance.post(_url, data: {'query': query});
      final body = response.data as Map<String, dynamic>;
      // GraphQL reports failures (including auth rejections from a
      // resolver's own guard) with HTTP 200 and an `errors` array, not a
      // non-2xx status — so DioException alone won't catch these.
      final errors = body['errors'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.first;
        final message = first is Map ? first['message'] as String? : null;
        throw ApiException(message ?? 'Something went wrong. Please try again.');
      }
      return body['data'] as Map<String, dynamic>? ?? {};
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

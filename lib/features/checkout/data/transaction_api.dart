import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../models/create_transaction_result.dart';
import '../models/verify_transaction_result.dart';

class TransactionApi {
  TransactionApi(this._dio);

  final Dio _dio;

  /// Creates a Razorpay order for enrolling in [courseId], optionally
  /// applying [discountCode] (send empty when the user has none).
  Future<CreateTransactionResult> createTransaction({
    required String courseId,
    required String discountCode,
    required String description,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.createTransaction,
        data: {
          'courseId': courseId,
          'type': 'ENROLLMENT',
          'currency': 'INR',
          'discountCode': discountCode,
          'description': description,
        },
      );
      return CreateTransactionResult.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Confirms a completed Razorpay payment server-side.
  Future<VerifyTransactionResult> verifyTransaction({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyTransaction,
        data: {
          'razorpayOrderId': razorpayOrderId,
          'razorpayPaymentId': razorpayPaymentId,
          'razorpaySignature': razorpaySignature,
        },
      );
      return VerifyTransactionResult.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

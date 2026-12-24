import 'package:dio/dio.dart';

import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';

class VerifyOtpResult {
  const VerifyOtpResult({
    required this.accessToken,
    this.refreshToken,
    required this.firstName,
  });

  final String accessToken;
  final String? refreshToken;
  final String firstName;
}

/// Result of requesting an OTP — [existingFirstName]/[existingLastName] are
/// only present when the email already belongs to a registered user, so the
/// caller can skip asking for a name and just collect the OTP.
class SendOtpResult {
  const SendOtpResult({this.existingFirstName, this.existingLastName});

  final String? existingFirstName;
  final String? existingLastName;

  bool get isExistingUser => existingFirstName != null;
}

class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// Exchanges a Google ID token for a SkillsYard session token.
  Future<String> googleLogin(String idToken) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.googleLogin,
        data: {'token': idToken},
      );
      return response.data['token'] as String;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Requests an email OTP be sent to [email].
  Future<SendOtpResult> sendOtp(String email) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.sendOtp,
        data: {'type': 'EMAIL', 'email': email},
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final userDetails = data['userDetails'] as Map<String, dynamic>?;
      return SendOtpResult(
        existingFirstName: userDetails?['firstName'] as String?,
        existingLastName: userDetails?['lastName'] as String?,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Verifies the email OTP and completes login/signup, returning the
  /// session tokens.
  Future<VerifyOtpResult> verifyOtp({
    required String firstName,
    required String lastName,
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.verifyOtp,
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'otp': otp,
          'otpType': 'EMAIL',
        },
      );
      final data = response.data['data'] as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>;
      return VerifyOtpResult(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String?,
        firstName: user['firstName'] as String,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Logs the current session out server-side. The access token is
  /// attached automatically by [AuthHeaderInterceptor].
  Future<void> logout() async {
    try {
      await _dio.post(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

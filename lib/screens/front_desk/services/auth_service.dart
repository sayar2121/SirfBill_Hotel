/// Authentication Service
library;

import 'package:dio/dio.dart';
import '../../../config/api_client.dart';
import '../models/auth_models.dart';

class FrontDeskAuthService {
  static final Dio _dio = ApiClient().dio;

  static Future<FrontDeskAuthUser?> getCurrentUser() async {
    try {
      final res = await _dio.get('/api/auth/debug/auth');
      if (res.data is Map) {
        return FrontDeskAuthUser.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static Future<OtpVerifyResponse?> sendOtp(OtpSendRequest request) async {
    try {
      final res = await _dio.post('/api/auth/send-otp', data: request.toJson());
      if (res.data is Map) {
        return OtpVerifyResponse.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  static Future<OtpVerifyResponse?> verifyOtp(OtpVerifyRequest request) async {
    try {
      final res =
          await _dio.post('/api/auth/verify-otp', data: request.toJson());
      if (res.data is Map) {
        return OtpVerifyResponse.fromJson(res.data as Map<String, dynamic>);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }
}

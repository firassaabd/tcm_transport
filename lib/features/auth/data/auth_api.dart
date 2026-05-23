import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import 'models/auth_response.dart';

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(dioClientProvider)),
);

/// Raw HTTP calls — no business logic.
class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  // ── POST /auth/login ──────────────────────────────
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return AuthResponse.fromJson(response.data!);
  }

  // ── POST /auth/logout ─────────────────────────────
  Future<void> logout() async {
    await _dio.post<void>(ApiEndpoints.logout);
  }

  // ── POST /auth/register ───────────────────────────
  Future<RegisterResponse> register(RegisterRequest req) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.register,
      data: req.toJson(),
    );
    return RegisterResponse.fromJson(response.data!);
  }

  // ── GET /auth/verify-email?token= ────────────────
  // Token is a UUID sent via email link — not a 6-digit OTP.
  Future<MessageResponse> verifyEmail(String token) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.verifyEmail,
      queryParameters: {'token': token},
    );
    return MessageResponse.fromJson(response.data!);
  }

  // ── POST /auth/forgot-password ────────────────────
  Future<MessageResponse> forgotPassword(String email) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
    return MessageResponse.fromJson(response.data!);
  }

  // ── POST /auth/reset-password ─────────────────────
  // token = UUID from email link; password = new password
  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _dio.post<void>(
      ApiEndpoints.resetPassword,
      data: {'token': token, 'password': password},
    );
  }
}

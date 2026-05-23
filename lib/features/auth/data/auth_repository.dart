import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/error_interceptor.dart';
import '../../../../core/utils/result.dart';
import 'auth_api.dart';
import 'models/auth_response.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) =>
      AuthRepository(ref.watch(authApiProvider), ref.watch(cookieJarProvider)),
);

/// Orchestrates auth API calls + local session persistence.
/// Always returns [Result<T>] — never throws.
///
/// Session strategy:
///   The server manages auth via HttpOnly session cookies.
///   We persist userId + role locally so the router can
///   decide which shell to show without a round-trip on startup.
class AuthRepository {
  const AuthRepository(this._api, this._cookieJar);

  final AuthApi _api;
  final dynamic _cookieJar; // PersistCookieJar

  // ── Login ─────────────────────────────────────────

  Future<Result<AuthResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.login(email: email, password: password);
      await _persistSession(response.user);
      return Success(response);
    } on DioException catch (e) {
      return Failure(_toApiException(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  // ── Register ──────────────────────────────────────

  Future<Result<RegisterResponse>> register(RegisterRequest req) async {
    try {
      final response = await _api.register(req);
      return Success(response);
    } on DioException catch (e) {
      return Failure(_toApiException(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  // ── Logout ────────────────────────────────────────

  Future<Result<void>> logout() async {
    try {
      await _api.logout();
    } catch (_) {
      // Always clear local session even if server call fails
    }
    await _clearSession();
    return const Success(null);
  }

  // ── Verify email ──────────────────────────────────

  Future<Result<MessageResponse>> verifyEmail(String token) async {
    try {
      final response = await _api.verifyEmail(token);
      return Success(response);
    } on DioException catch (e) {
      return Failure(_toApiException(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  // ── Forgot password ───────────────────────────────

  Future<Result<MessageResponse>> forgotPassword(String email) async {
    try {
      final response = await _api.forgotPassword(email);
      return Success(response);
    } on DioException catch (e) {
      return Failure(_toApiException(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  // ── Reset password ────────────────────────────────

  Future<Result<void>> resetPassword({
    required String token,
    required String password,
  }) async {
    try {
      await _api.resetPassword(token: token, password: password);
      return const Success(null);
    } on DioException catch (e) {
      return Failure(_toApiException(e));
    } catch (e) {
      return Failure(ApiException(message: e.toString()));
    }
  }

  // ── Session helpers ───────────────────────────────

  Future<void> _persistSession(AuthUser user) async {
    final prefs = await SharedPreferences.getInstance();
    // Map API role → app internal role and store
    final appRole = AppConstants.mapApiRole(user.role);
    await prefs.setString(AppConstants.prefUserId, user.id);
    await prefs.setString(AppConstants.prefUserRole, appRole);
    await prefs.setString(AppConstants.prefUserEmail, user.email);
    // prefAccessToken is an alias for prefUserId — keeps router redirect working
    await prefs.setString(AppConstants.prefAccessToken, user.id);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefUserId);
    await prefs.remove(AppConstants.prefUserRole);
    await prefs.remove(AppConstants.prefUserEmail);
    await prefs.remove(AppConstants.prefAccessToken);
    // Clear server session cookies
    try {
      await _cookieJar.deleteAll();
    } catch (_) {}
  }

  Future<bool> get isLoggedIn async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(AppConstants.prefUserId);
    return id != null && id.isNotEmpty;
  }

  Future<String?> get userId async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefUserId);
  }

  Future<String?> get userRole async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefUserRole);
  }

  // ── Error mapping ─────────────────────────────────

  ApiException _toApiException(DioException e) {
    // Must check 403 "not verified" BEFORE the early ApiException return,
    // because the ErrorInterceptor wraps it as ApiException("Account not verified")
    // which would short-circuit before we can emit the sentinel.
    if (e.response?.statusCode == 403) {
      final serverMsg = (e.response?.data is Map
              ? (e.response!.data['message'] as String?)
              : null) ??
          (e.error is ApiException
              ? (e.error as ApiException).message
              : null) ??
          '';
      if (serverMsg.toLowerCase().contains('not verified')) {
        return const ApiException(message: 'ACCOUNT_NOT_VERIFIED');
      }
      return const ApiException(message: 'Your account is not active.');
    }

    if (e.error is ApiException) return e.error as ApiException;

    // Try to extract server error message
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] as String?;
      if (msg != null && msg.isNotEmpty) return ApiException(message: msg);
    }

    return switch (e.response?.statusCode) {
      400 => const ApiException(
        message: 'Invalid request. Please check your input.',
      ),
      401 => const ApiException(message: 'Incorrect email or password.'),
      404 => const ApiException(message: 'Account not found.'),
      409 => const ApiException(
        message: 'An account with this email already exists.',
      ),
      422 => const ApiException(
        message: 'Validation error. Please check your input.',
      ),
      429 => const ApiException(
        message: 'Too many attempts. Please wait and try again.',
      ),
      _ => ApiException(message: e.message ?? 'An unexpected error occurred.'),
    };
  }
}

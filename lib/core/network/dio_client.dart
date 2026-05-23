import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'error_interceptor.dart';

/// Singleton PersistCookieJar — keeps session cookies across app restarts.
/// The server uses HttpOnly session cookies (no JWT in body).
final cookieJarProvider = Provider<PersistCookieJar>((ref) {
  throw UnimplementedError('Call initCookieJar() before using this provider');
});

/// Call once from main.dart before runApp to wire up the cookie jar.
Future<PersistCookieJar> initCookieJar() async {
  final dir = await getApplicationDocumentsDirectory();
  return PersistCookieJar(
    storage: FileStorage('${dir.path}/.cookies/'),
    ignoreExpires: false,
  );
}

final dioClientProvider = Provider<Dio>((ref) {
  final baseUrl = dotenv.env['API_BASE_URL'] ?? '';
  final timeoutMs = int.tryParse(dotenv.env['API_TIMEOUT'] ?? '') ?? 30000;

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: Duration(milliseconds: timeoutMs),
      receiveTimeout: Duration(milliseconds: timeoutMs),
      sendTimeout: Duration(milliseconds: timeoutMs),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      responseType: ResponseType.json,
      // Important: allow server to set / receive session cookies
      extra: {'withCredentials': true},
    ),
  );

  dio.interceptors.addAll([
    // 1. Cookie manager — automatically sends session cookies
    CookieManager(ref.read(cookieJarProvider)),

    // 2. Error: maps Dio errors to domain failures
    ErrorInterceptor(),

    // 3. Logger: dev-only
    if (dotenv.env['APP_ENV'] != 'production')
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
  ]);

  return dio;
});

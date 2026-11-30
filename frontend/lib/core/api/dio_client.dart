import 'dart:async';

import 'package:dio/dio.dart';
import 'package:hive/hive.dart';

import '../auth/auth_state_notifier.dart';
import '../constants/api_constants.dart';

class DioClient {
  late final Dio dio;
  final Box _box;

  DioClient(this._box, AuthStateNotifier authStateNotifier) {
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      // Don't force Content-Type globally: it breaks multipart/form-data uploads.
      headers: {'Accept': 'application/json'},
    ));

    dio.interceptors.add(AuthInterceptor(_box, dio, authStateNotifier));
  }
}

class AuthInterceptor extends Interceptor {
  final Box _box;
  final Dio _dio;
  final AuthStateNotifier _authStateNotifier;

  Future<String?>? _refreshing;

  AuthInterceptor(this._box, this._dio, this._authStateNotifier);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _box.get('access_token');
    if (token is String && token.isNotEmpty && options.extra['skipAuth'] != true) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final options = err.requestOptions;
    final isAuthEndpoint = options.path.contains('/auth/');

    if (statusCode != 401 || isAuthEndpoint || options.extra['retried'] == true) {
      // A retried request that is still unauthorized means the refreshed token is
      // not usable; drop the local session so the router sends the user to login.
      if (statusCode == 401 && !isAuthEndpoint) {
        await _clearSession();
      }
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessToken();
    if (newAccessToken == null) {
      await _clearSession();
      handler.next(err);
      return;
    }

    try {
      options.extra['retried'] = true;
      options.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await _dio.fetch(options);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _clearSession();
      }
      handler.next(retryError);
    }
  }

  Future<String?> _refreshAccessToken() {
    // Several requests can fail with 401 at the same time. Refresh once and let
    // all of them retry with the same new token.
    return _refreshing ??= _performRefresh().whenComplete(() {
      _refreshing = null;
    });
  }

  Future<String?> _performRefresh() async {
    final refreshToken = _box.get('refresh_token');
    if (refreshToken is! String || refreshToken.isEmpty) return null;

    try {
      final response = await _dio.post(
        ApiConstants.authRefresh,
        data: {'token': refreshToken},
        options: Options(
          headers: {'Authorization': ''},
          extra: {'skipAuth': true},
        ),
      );

      final data = response.data;
      if (data is! Map) return null;

      final newAccessToken = data['accessToken'];
      if (newAccessToken is! String || newAccessToken.isEmpty) return null;

      await _box.put('access_token', newAccessToken);
      final newRefreshToken = data['refreshToken'];
      if (newRefreshToken is String && newRefreshToken.isNotEmpty) {
        await _box.put('refresh_token', newRefreshToken);
      }

      return newAccessToken;
    } catch (_) {
      return null;
    }
  }

  Future<void> _clearSession() async {
    await _box.delete('access_token');
    await _box.delete('refresh_token');
    _authStateNotifier.setAuthenticated(false);
  }
}

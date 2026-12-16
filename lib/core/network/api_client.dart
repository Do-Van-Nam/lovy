import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'api_exception.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'token_store.dart';

/// Thin wrapper over Dio for the Lovy API. Every method returns the
/// decoded body and throws an [ApiException] on failure.
///
/// Interceptors run in this order: [AuthInterceptor] (session),
/// [ErrorInterceptor] (typed errors), [LoggingInterceptor] (debug only).
class ApiClient {
  /// [adapter] replaces the HTTP transport in tests.
  ApiClient(TokenStore tokens, {HttpClientAdapter? adapter}) {
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
      _bare.httpClientAdapter = adapter;
    }
    _dio.interceptors.addAll([
      AuthInterceptor(
        tokens: tokens,
        dio: _dio,
        refreshDio: _bare,
        onSessionExpired: () => onSessionExpired?.call(),
      ),
      ErrorInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
    ]);
    _bare.interceptors.addAll([
      ErrorInterceptor(),
      if (kDebugMode) LoggingInterceptor(),
    ]);
  }

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );

  /// No session: used for the refresh call itself and for uploads to
  /// presigned storage URLs, which must not carry our bearer token.
  final Dio _bare = Dio(
    BaseOptions(
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.uploadTimeout,
      sendTimeout: ApiConstants.uploadTimeout,
    ),
  );

  /// Called when the session cannot be renewed (refresh token expired,
  /// revoked or reused): the app should go back to the login screen.
  void Function()? onSessionExpired;

  Options _opts(bool public) =>
      Options(extra: {AuthInterceptor.publicKey: public});

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool public = false,
    CancelToken? cancelToken,
  }) =>
      _send(() => _dio.get<dynamic>(
            path,
            queryParameters: query,
            options: _opts(public),
            cancelToken: cancelToken,
          ));

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool public = false,
    CancelToken? cancelToken,
  }) =>
      _send(() => _dio.post<dynamic>(
            path,
            data: body,
            queryParameters: query,
            options: _opts(public),
            cancelToken: cancelToken,
          ));

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) =>
      _send(() => _dio.put<dynamic>(
            path,
            data: body,
            queryParameters: query,
            options: _opts(false),
            cancelToken: cancelToken,
          ));

  Future<dynamic> patch(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) =>
      _send(() => _dio.patch<dynamic>(
            path,
            data: body,
            queryParameters: query,
            options: _opts(false),
            cancelToken: cancelToken,
          ));

  Future<dynamic> delete(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
  }) =>
      _send(() => _dio.delete<dynamic>(
            path,
            data: body,
            queryParameters: query,
            options: _opts(false),
            cancelToken: cancelToken,
          ));

  /// PUTs raw bytes to a presigned storage URL.
  Future<void> putBytes(
    String url,
    Uint8List bytes, {
    Map<String, String> headers = const {},
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) =>
      _send(
        () => _bare.put<dynamic>(
          url,
          data: Stream.fromIterable([bytes]),
          options: Options(
            headers: {...headers, Headers.contentLengthHeader: bytes.length},
            responseType: ResponseType.plain,
          ),
          cancelToken: cancelToken,
          onSendProgress: onSendProgress,
        ),
      );

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

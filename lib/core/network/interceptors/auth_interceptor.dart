import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../api_exception.dart';
import '../token_store.dart';

/// Signs requests and keeps the API session alive.
///
/// - Adds `Authorization: Bearer …` to every call not marked [publicKey].
/// - Renews the access token before it expires, and once more on a 401,
///   with a single refresh in flight however many calls are waiting.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._tokens,
    required this._dio,
    required this._refreshDio,
    required this._onSessionExpired,
  });

  final TokenStore _tokens;

  /// Replays a request after a successful refresh.
  final Dio _dio;

  /// Sends the refresh call; must not carry this interceptor.
  final Dio _refreshDio;

  final void Function() _onSessionExpired;

  Future<AuthTokens?>? _refreshing;

  /// `Options.extra` flag for calls that need no session.
  static const publicKey = 'lovy.public';
  static const _retriedKey = 'lovy.retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[publicKey] == true) return handler.next(options);
    try {
      var tokens = await _tokens.read();
      if (tokens != null &&
          !tokens.accessValid(DateTime.now(), ApiConstants.accessTokenLeeway)) {
        tokens = await _refresh();
      }
      if (tokens == null) {
        throw const ApiException(
          code: ApiErrorCode.unauthenticated,
          status: 401,
        );
      }
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    } catch (e, st) {
      // `true`: still run the error interceptors, so the failure is logged.
      return handler.reject(
        DioException(requestOptions: options, error: e, stackTrace: st),
        true,
      );
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[publicKey] == true ||
        options.extra[_retriedKey] == true) {
      return handler.next(err);
    }
    // The access token was rejected (revoked session, clock skew…): renew
    // once and replay the request.
    final Response<dynamic> response;
    try {
      final tokens = await _refresh(force: true);
      if (tokens == null) return handler.next(err);
      options.extra[_retriedKey] = true;
      response = await _dio.fetch<dynamic>(options);
    } on DioException catch (e) {
      return handler.next(e);
    } catch (e, st) {
      return handler.next(
        DioException(requestOptions: options, error: e, stackTrace: st),
      );
    }
    handler.resolve(response);
  }

  /// Swaps the refresh token for a new pair. Concurrent callers share the
  /// same in-flight request, since the server rotates refresh tokens and
  /// treats a second use of the old one as theft.
  ///
  /// Returns null (and ends the session) when renewal is refused.
  Future<AuthTokens?> _refresh({bool force = false}) {
    return _refreshing ??= _doRefresh(force).whenComplete(() {
      _refreshing = null;
    });
  }

  Future<AuthTokens?> _doRefresh(bool force) async {
    final current = await _tokens.read();
    if (current == null) return null;
    final now = DateTime.now();
    if (!force && current.accessValid(now, ApiConstants.accessTokenLeeway)) {
      return current;
    }
    if (!current.refreshValid(now)) {
      await _expire();
      return null;
    }
    try {
      final res = await _refreshDio.post<dynamic>(
        '${ApiConstants.baseUrl}/auth/refresh',
        data: {'refreshToken': current.refreshToken},
        options: Options(contentType: Headers.jsonContentType),
      );
      final tokens = AuthTokens.fromJson(res.data as Map<String, dynamic>);
      await _tokens.save(tokens);
      return tokens;
    } on DioException catch (e) {
      final error = ApiException.fromDio(e);
      // Only a definitive refusal ends the session; being offline must
      // not sign the user out.
      if (error.status == 401 || error.status == 403) {
        await _expire();
        return null;
      }
      throw error;
    }
  }

  Future<void> _expire() async {
    await _tokens.clear();
    _onSessionExpired();
  }
}

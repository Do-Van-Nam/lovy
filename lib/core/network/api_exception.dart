import 'dart:io';

import 'package:dio/dio.dart';

/// Machine-readable error codes the API returns in Problem Details bodies
/// (mirrors `ErrorCode` in the backend's `@lovy/contracts`).
abstract final class ApiErrorCode {
  static const validationFailed = 'VALIDATION_FAILED';
  static const unauthenticated = 'UNAUTHENTICATED';
  static const forbidden = 'FORBIDDEN';
  static const notFound = 'NOT_FOUND';
  static const conflict = 'CONFLICT';
  static const rateLimited = 'RATE_LIMITED';
  static const payloadTooLarge = 'PAYLOAD_TOO_LARGE';
  static const internal = 'INTERNAL';
  static const firebaseTokenInvalid = 'FIREBASE_TOKEN_INVALID';
  static const authProviderNotAllowed = 'AUTH_PROVIDER_NOT_ALLOWED';
  static const emailNotVerified = 'EMAIL_NOT_VERIFIED';
  static const refreshTokenReused = 'REFRESH_TOKEN_REUSED';
  static const coupleNotFound = 'COUPLE_NOT_FOUND';
  static const alreadyInCouple = 'ALREADY_IN_COUPLE';
  static const inviteCodeInvalid = 'INVITE_CODE_INVALID';
  static const coupleFull = 'COUPLE_FULL';
  static const memoryNotFound = 'MEMORY_NOT_FOUND';
  static const uploadKeyInvalid = 'UPLOAD_KEY_INVALID';

  /// Client-side: no response (offline, timeout, DNS…).
  static const network = 'NETWORK';

  /// Client-side: the caller cancelled the request; nothing to show.
  static const cancelled = 'CANCELLED';

  /// Client-side: anything else that went wrong before a usable response.
  static const unknown = 'UNKNOWN';
}

/// An API failure reduced to what the UI needs: a stable [code] to pick a
/// localized message from, the HTTP [status] and the server's [detail].
class ApiException implements Exception {
  const ApiException({
    required this.code,
    this.status,
    this.detail,
  });

  final String code;
  final int? status;
  final String? detail;

  bool get isNetwork => code == ApiErrorCode.network;
  bool get isCancelled => code == ApiErrorCode.cancelled;

  /// Builds one from whatever Dio threw, reading an RFC 9457 body if the
  /// server sent one.
  factory ApiException.fromDio(DioException e) {
    final inner = e.error;
    if (inner is ApiException) return inner;

    final response = e.response;
    if (response == null) {
      return ApiException(
        code: switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.connectionError =>
            ApiErrorCode.network,
          DioExceptionType.cancel => ApiErrorCode.cancelled,
          _ when inner is SocketException => ApiErrorCode.network,
          _ => ApiErrorCode.unknown,
        },
        detail: e.message ?? inner?.toString(),
      );
    }

    final data = response.data;
    if (data is Map && data['code'] is String) {
      return ApiException(
        code: data['code'] as String,
        status: response.statusCode,
        detail: data['detail'] as String? ?? data['title'] as String?,
      );
    }
    return ApiException(
      code: switch (response.statusCode) {
        401 => ApiErrorCode.unauthenticated,
        403 => ApiErrorCode.forbidden,
        404 => ApiErrorCode.notFound,
        413 => ApiErrorCode.payloadTooLarge,
        429 => ApiErrorCode.rateLimited,
        _ => ApiErrorCode.internal,
      },
      status: response.statusCode,
    );
  }

  @override
  String toString() => 'ApiException($code, $status, $detail)';
}

import 'package:dio/dio.dart';

import '../api_exception.dart';

/// Classifies every Dio failure into an [ApiException], carried in
/// [DioException.error]. The UI picks its copy with `errorMessage`.
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err.copyWith(error: ApiException.fromDio(err)));
  }
}

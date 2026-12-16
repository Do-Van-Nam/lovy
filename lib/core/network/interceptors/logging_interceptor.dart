import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Prints every request, response and error. Debug builds only.
///
/// Credentials are masked, and query strings are cut from URLs inside
/// bodies and from storage calls: presigned URLs grant access to photos.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor({Logger? logger})
      : _logger = logger ??
            Logger(
              printer: PrettyPrinter(
                methodCount: 0,
                errorMethodCount: 0,
                noBoxingByDefault: true,
              ),
            );

  final Logger _logger;

  static const _startKey = 'lovy.log.start';
  static const _loggedKey = 'lovy.log.error';
  static const _maxBody = 4000;
  static const _mask = '***';
  static const _secretKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'idtoken',
    'accesstoken',
    'refreshtoken',
    'password',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    _logger.i(
      '┌── API Request ─────────────────────────────\n'
      '│ ${options.method} ${_url(options)}\n'
      '│ Headers: ${_redact(options.headers)}\n'
      '│ Data: ${_body(options.data)}\n'
      '└────────────────────────────────────────────',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _logger.i(
      '┌── API Response ────────────────────────────\n'
      '│ ${options.method} ${_url(options)}\n'
      '│ Status: ${response.statusCode}${_elapsed(options)}\n'
      '│ Data: ${_body(response.data)}\n'
      '└────────────────────────────────────────────',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    // A request replayed after a refresh fails through this chain twice.
    if (options.extra[_loggedKey] != true) {
      options.extra[_loggedKey] = true;
      _logger.e(
        '┌── API Error ───────────────────────────────\n'
        '│ ${options.method} ${_url(options)}\n'
        '│ Status: ${err.response?.statusCode}${_elapsed(options)}\n'
        '│ Type: ${err.type.name}\n'
        '│ Error: ${err.error ?? err.message}\n'
        '│ Data: ${_body(err.response?.data)}\n'
        '└────────────────────────────────────────────',
      );
    }
    handler.next(err);
  }

  static String _elapsed(RequestOptions options) {
    final start = options.extra[_startKey];
    if (start is! DateTime) return '';
    return ' (${DateTime.now().difference(start).inMilliseconds} ms)';
  }

  /// Only our own API has a base URL; other calls go to presigned URLs.
  static String _url(RequestOptions options) {
    final url = options.uri.toString();
    return options.baseUrl.isEmpty ? _cutQuery(url) : url;
  }

  static String _cutQuery(String url) {
    final query = url.indexOf('?');
    return query < 0 ? url : '${url.substring(0, query)}?$_mask';
  }

  static String _body(Object? data) {
    if (data == null) return 'null';
    if (data is Stream) return '<binary>';
    if (data is FormData) {
      return 'FormData (${data.fields.length} fields, '
          '${data.files.length} files)';
    }
    String text;
    try {
      // Indented, because logcat truncates long single lines.
      text = const JsonEncoder.withIndent('  ').convert(_redact(data));
    } catch (_) {
      text = '<${data.runtimeType}>';
    }
    if (text.length > _maxBody) {
      text = '${text.substring(0, _maxBody)}… (${text.length} chars)';
    }
    return text.replaceAll('\n', '\n│ ');
  }

  static Object? _redact(Object? value) => switch (value) {
        Map() => {
            for (final e in value.entries)
              '${e.key}': _secretKeys.contains('${e.key}'.toLowerCase())
                  ? _mask
                  : _redact(e.value),
          },
        List() => value.map(_redact).toList(),
        String() when value.startsWith('http') => _cutQuery(value),
        _ => value,
      };
}

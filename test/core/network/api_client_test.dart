import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:lovy/core/network/api_client.dart';
import 'package:lovy/core/network/api_exception.dart';
import 'package:lovy/core/network/interceptors/logging_interceptor.dart';
import 'package:lovy/core/network/token_store.dart';

class _MemoryTokenStore extends TokenStore {
  _MemoryTokenStore(this.tokens);
  AuthTokens? tokens;

  @override
  Future<AuthTokens?> read() async => tokens;
  @override
  Future<void> save(AuthTokens t) async => tokens = t;
  @override
  Future<void> clear() async => tokens = null;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);
  final ResponseBody Function(RequestOptions) handler;
  final List<RequestOptions> calls = [];

  int count(String path) => calls.where((c) => c.path.endsWith(path)).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _Output extends LogOutput {
  final List<String> lines = [];
  @override
  void output(OutputEvent event) => lines.addAll(event.lines);
}

ResponseBody _json(int status, Object body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Map<String, dynamic> _tokenJson(String access) => {
      'accessToken': access,
      'accessTokenExpiresAt':
          DateTime.now().add(const Duration(minutes: 15)).toIso8601String(),
      'refreshToken': 'refresh-$access',
      'refreshTokenExpiresAt':
          DateTime.now().add(const Duration(days: 60)).toIso8601String(),
    };

void main() {
  late _MemoryTokenStore store;
  setUp(() => store = _MemoryTokenStore(AuthTokens.fromJson(_tokenJson('old'))));

  ResponseBody server(RequestOptions o) {
    if (o.path.endsWith('/auth/refresh')) return _json(200, _tokenJson('new'));
    return o.headers['Authorization'] == 'Bearer new'
        ? _json(200, {'ok': true})
        : _json(401, {'code': 'UNAUTHENTICATED'});
  }

  test('concurrent 401s share one refresh and are replayed', () async {
    final adapter = _Adapter(server);
    final api = ApiClient(store, adapter: adapter);

    final results = await Future.wait([api.get('/me'), api.get('/couple')]);

    expect(results, everyElement({'ok': true}));
    expect(adapter.count('/auth/refresh'), 1);
    expect(store.tokens!.accessToken, 'new');
  });

  test('a refused refresh ends the session', () async {
    final api = ApiClient(
      store,
      adapter: _Adapter((_) => _json(401, {'code': 'UNAUTHENTICATED'})),
    );
    var expired = 0;
    api.onSessionExpired = () => expired++;

    await expectLater(
      api.get('/me'),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 401)),
    );
    expect(expired, 1);
    expect(store.tokens, isNull);
  });

  test('being offline during a refresh keeps the session', () async {
    final api = ApiClient(
      store,
      adapter: _Adapter((o) {
        if (o.path.endsWith('/auth/refresh')) {
          throw DioException.connectionError(requestOptions: o, reason: 'x');
        }
        return _json(401, {'code': 'UNAUTHENTICATED'});
      }),
    );

    await expectLater(
      api.get('/me'),
      throwsA(isA<ApiException>().having((e) => e.isNetwork, 'network', true)),
    );
    expect(store.tokens, isNotNull);
  });

  test('signed-out calls fail without reaching the server', () async {
    store.tokens = null;
    final adapter = _Adapter(server);

    await expectLater(
      ApiClient(store, adapter: adapter).get('/me'),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', ApiErrorCode.unauthenticated)),
    );
    expect(adapter.calls, isEmpty);
  });

  test('logs mask credentials and presigned query strings', () async {
    final output = _Output();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = _Adapter((_) => _json(200, {
            'accessToken': 'SECRET-a',
            'user': {'name': 'Nam'},
            'photos': ['https://s3.test/p.jpg?sig=SECRET-b'],
          }))
      ..interceptors.add(LoggingInterceptor(
        logger: Logger(
          filter: ProductionFilter(),
          printer: SimplePrinter(colors: false),
          output: output,
        ),
      ));

    await dio.post<dynamic>(
      '/auth/firebase',
      data: {'idToken': 'SECRET-c', 'locale': 'vi'},
      options: Options(headers: {'Authorization': 'Bearer SECRET-d'}),
    );

    final log = output.lines.join('\n');
    expect(log, isNot(contains('SECRET')));
    expect(log, contains('"locale": "vi"'));
    expect(log, contains('"name": "Nam"'));
    expect(log, contains('POST https://api.test/auth/firebase'));
  });
}

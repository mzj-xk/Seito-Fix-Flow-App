import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

typedef _LogEntry = ({
  ApiLogLevel level,
  String event,
  Map<String, Object?> fields,
});

class _RecordingLogger implements ApiLogger {
  final List<_LogEntry> entries = [];

  @override
  void log(
    ApiLogLevel level,
    String event, {
    Map<String, Object?> fields = const {},
  }) {
    entries.add((level: level, event: event, fields: fields));
  }

  _LogEntry? first(String event) {
    for (final entry in entries) {
      if (entry.event == event) return entry;
    }
    return null;
  }
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? body, int status) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Map<String, dynamic> _envelope({
  int code = 200000,
  Object? data,
  String message = 'OK',
  String traceId = 'trace-1',
}) =>
    {
      'code': code,
      'message': message,
      'data': data,
      'traceId': traceId,
      'timestamp': '2026-12-08T10:30:00.000Z',
    };

ApiClient _client(
  _FakeAdapter adapter, {
  TokenProvider? tokenProvider,
  ApiLogger? logger,
  void Function()? onUnauthenticated,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://test.local/api',
      validateStatus: (_) => true,
    ),
  )..httpClientAdapter = adapter;

  return ApiClient(
    dio: dio,
    logger: logger ?? const NoopApiLogger(),
    tokenProvider: tokenProvider,
    onUnauthenticated: onUnauthenticated,
  );
}

void main() {
  group('ApiClient success', () {
    test('unwraps the envelope and logs without leaking query values', () async {
      final adapter = _FakeAdapter(
        (_) async => _json(_envelope(data: {'id': 'wo-1'}), 200),
      );
      final logger = _RecordingLogger();
      final client = _client(adapter, logger: logger);

      final result = await client.get<Map<String, dynamic>>(
        '/work-orders',
        query: {'keyword': 'Cafe de Coral'},
        parse: (data) => data! as Map<String, dynamic>,
      );

      expect(result['id'], 'wo-1');
      expect(adapter.requests.single.queryParameters['keyword'], 'Cafe de Coral');

      final request = logger.first('request')!;
      expect(request.fields['queryKeys'], 'keyword');
      expect(request.fields.toString(), isNot(contains('Cafe')));

      final response = logger.first('response')!;
      expect(response.fields['code'], 200000);
      expect(response.fields['traceId'], 'trace-1');
      expect(response.fields['durationMs'], isA<int>());
    });

    test('attaches the bearer token', () async {
      final adapter = _FakeAdapter((_) async => _json(_envelope(), 200));
      final client = _client(adapter, tokenProvider: () async => 'token-abc');

      await client.get<void>('/auth/me', parse: (_) {});

      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer token-abc',
      );
    });
  });

  group('ApiClient failures', () {
    test('business 4xx keeps the code and traceId', () async {
      final adapter = _FakeAdapter(
        (_) async => _json(
          _envelope(code: 400001, message: 'Validation failed', data: {'fields': {}}),
          400,
        ),
      );
      final logger = _RecordingLogger();
      final client = _client(adapter, logger: logger);

      await expectLater(
        client.post<void>('/work-orders', body: {}, parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.business)
              .having((e) => e.code, 'code', 400001)
              .having((e) => e.traceId, 'traceId', 'trace-1')
              .having((e) => e.failureCode, 'failureCode', FailureCode.validation),
        ),
      );

      final failure = logger.first('response.failed')!;
      expect(failure.level, ApiLogLevel.warn);
      expect(failure.fields['code'], 400001);
    });

    test('notifies the session coordinator only for auth-token failures', () async {
      var notified = 0;
      final adapter = _FakeAdapter(
        (_) async => _json(_envelope(code: 401002, message: 'Missing token'), 401),
      );
      final client = _client(adapter, onUnauthenticated: () => notified++);

      await expectLater(
        client.get<void>('/work-orders', parse: (_) {}),
        throwsA(isA<ApiException>()),
      );
      expect(notified, 1);

      final badPassword = _FakeAdapter(
        (_) async => _json(_envelope(code: 401001, message: 'Bad login'), 401),
      );
      final loginClient = _client(badPassword, onUnauthenticated: () => notified++);

      await expectLater(
        loginClient.post<void>('/auth/login', body: {}, parse: (_) {}),
        throwsA(isA<ApiException>()),
      );
      expect(notified, 1, reason: 'wrong password is not a session expiry');
    });

    test('unknown business codes fall back to FailureCode.unknown', () async {
      final adapter = _FakeAdapter(
        (_) async => _json(_envelope(code: 418001, message: 'Teapot'), 418),
      );
      final client = _client(adapter);

      await expectLater(
        client.get<void>('/weird', parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.code, 'code', 418001)
              .having((e) => e.failureCode, 'failureCode', FailureCode.unknown),
        ),
      );
    });

    test('5xx is classified as server, not local network', () async {
      final adapter = _FakeAdapter(
        (_) async => _json(_envelope(code: 500001, message: 'boom'), 500),
      );
      final logger = _RecordingLogger();
      final client = _client(adapter, logger: logger);

      await expectLater(
        client.get<void>('/work-orders', parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.isServer, 'isServer', true)
              .having((e) => e.isLocalNetwork, 'isLocalNetwork', false)
              .having((e) => e.failureCode, 'failureCode', FailureCode.server),
        ),
      );

      expect(logger.first('response.failed')!.level, ApiLogLevel.error);
    });

    test('connection error is classified as local network', () async {
      final adapter = _FakeAdapter(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );
      final client = _client(adapter);

      await expectLater(
        client.get<void>('/work-orders', parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.network)
              .having((e) => e.isLocalNetwork, 'isLocalNetwork', true)
              .having((e) => e.isServer, 'isServer', false)
              .having((e) => e.failureCode, 'failureCode', FailureCode.network),
        ),
      );
    });

    test('timeout is classified as local timeout', () async {
      final adapter = _FakeAdapter(
        (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      );
      final client = _client(adapter);

      await expectLater(
        client.get<void>('/work-orders', parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.timeout)
              .having((e) => e.failureCode, 'failureCode', FailureCode.timeout),
        ),
      );
    });

    test('non-envelope body is rejected', () async {
      final adapter = _FakeAdapter((_) async => _json('Bad Gateway', 502));
      final client = _client(adapter);

      await expectLater(
        client.get<void>('/work-orders', parse: (_) {}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.kind, 'kind', ApiErrorKind.server)
              .having((e) => e.httpStatus, 'httpStatus', 502),
        ),
      );
    });
  });

  group('ApiClient request coalescing', () {
    test('identical in-flight GETs share one request', () async {
      final completer = Completer<ResponseBody>();
      final adapter = _FakeAdapter((_) => completer.future);
      final client = _client(adapter);

      final first = client.get<String>(
        '/work-orders',
        query: {'page': 1},
        parse: (data) => data! as String,
      );
      final second = client.get<String>(
        '/work-orders',
        query: {'page': 1},
        parse: (data) => data! as String,
      );

      completer.complete(_json(_envelope(data: 'ok'), 200));

      expect(await first, 'ok');
      expect(await second, 'ok');
      expect(adapter.requests, hasLength(1));
    });

    test('different queries are not coalesced', () async {
      final adapter = _FakeAdapter(
        (_) async => _json(_envelope(data: 'ok'), 200),
      );
      final client = _client(adapter);

      await client.get<String>('/work-orders', query: {'page': 1}, parse: (d) => d! as String);
      await client.get<String>('/work-orders', query: {'page': 2}, parse: (d) => d! as String);

      expect(adapter.requests, hasLength(2));
    });
  });
}

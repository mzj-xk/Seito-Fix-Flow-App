import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

typedef FakeHandler = Future<ResponseBody> Function(RequestOptions options);

/// Dio adapter double: records requests and returns canned responses.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final FakeHandler handler;
  final List<RequestOptions> requests = [];

  RequestOptions get lastRequest => requests.last;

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

ResponseBody jsonResponse(Object? body, int status) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

Map<String, dynamic> envelope({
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

ApiClient fakeApiClient(
  FakeAdapter adapter, {
  TokenProvider? tokenProvider,
  ApiLogger logger = const NoopApiLogger(),
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://test.local/api',
      validateStatus: (_) => true,
    ),
  )..httpClientAdapter = adapter;

  return ApiClient(
    dio: dio,
    logger: logger,
    tokenProvider: tokenProvider,
  );
}

class RecordingLogger implements ApiLogger {
  final List<({ApiLogLevel level, String event, Map<String, Object?> fields})>
      entries = [];

  @override
  void log(
    ApiLogLevel level,
    String event, {
    Map<String, Object?> fields = const {},
  }) {
    entries.add((level: level, event: event, fields: fields));
  }

  ({ApiLogLevel level, String event, Map<String, Object?> fields})? first(
    String event,
  ) {
    for (final entry in entries) {
      if (entry.event == event) return entry;
    }
    return null;
  }
}

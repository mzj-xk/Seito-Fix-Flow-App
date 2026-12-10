import 'dart:async';

import 'package:dio/dio.dart';
import 'package:seito_fix_flow/shared/network/api_config.dart';
import 'package:seito_fix_flow/shared/network/api_envelope.dart';
import 'package:seito_fix_flow/shared/network/api_error_codes.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

typedef TokenProvider = Future<String?> Function();

/// Industrial-grade HTTP entry point.
///
/// - unwraps the `{ code, message, data, traceId, timestamp }` envelope
/// - normalises every failure into [ApiException] (local network vs server)
/// - logs method / path / status / code / traceId / duration (never secrets)
/// - de-duplicates identical in-flight GETs so double taps hit the server once
class ApiClient {
  ApiClient({
    required Dio dio,
    required ApiLogger logger,
    TokenProvider? tokenProvider,
    void Function()? onUnauthenticated,
  })  : _dio = dio,
        _logger = logger,
        _tokenProvider = tokenProvider,
        _onUnauthenticated = onUnauthenticated;

  factory ApiClient.create({
    ApiConfig config = const ApiConfig(baseUrl: 'http://localhost:3000/api'),
    ApiLogger logger = const ConsoleApiLogger(),
    TokenProvider? tokenProvider,
    void Function()? onUnauthenticated,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        sendTimeout: config.sendTimeout,
        receiveTimeout: config.receiveTimeout,
        responseType: ResponseType.json,
        // We classify statuses ourselves so 4xx keeps its envelope code.
        validateStatus: (_) => true,
      ),
    );
    return ApiClient(
      dio: dio,
      logger: logger,
      tokenProvider: tokenProvider,
      onUnauthenticated: onUnauthenticated,
    );
  }

  final Dio _dio;
  final ApiLogger _logger;
  final TokenProvider? _tokenProvider;
  final void Function()? _onUnauthenticated;

  final Map<String, Future<Object?>> _inFlight = {};

  Future<T> get<T>(
    String path, {
    Map<String, Object?>? query,
    required T Function(Object? data) parse,
  }) {
    return _send(
      method: 'GET',
      path: path,
      query: query,
      parse: parse,
    );
  }

  Future<T> post<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    bool dedupe = true,
    required T Function(Object? data) parse,
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      headers: headers,
      dedupe: dedupe,
      parse: parse,
    );
  }

  Future<T> patch<T>(
    String path, {
    Object? body,
    Map<String, String>? headers,
    required T Function(Object? data) parse,
  }) {
    return _send(
      method: 'PATCH',
      path: path,
      body: body,
      headers: headers,
      parse: parse,
    );
  }

  Future<T> _send<T>({
    required String method,
    required String path,
    required T Function(Object? data) parse,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
    bool dedupe = true,
  }) {
    final signature = _signature(method, path, query);
    if (dedupe) {
      final existing = _inFlight[signature];
      if (existing != null) {
        _logger.log(
          ApiLogLevel.debug,
          'request.dedupe',
          fields: {'method': method, 'path': path},
        );
        return existing.then((value) => value as T);
      }
    }

    final future = _execute(
      method: method,
      path: path,
      query: query,
      body: body,
      headers: headers,
      parse: parse,
    );

    if (!dedupe) {
      return future;
    }

    _inFlight[signature] = future;
    return future.whenComplete(() => _inFlight.remove(signature));
  }

  Future<T> _execute<T>({
    required String method,
    required String path,
    required T Function(Object? data) parse,
    Map<String, Object?>? query,
    Object? body,
    Map<String, String>? headers,
  }) async {
    final stopwatch = Stopwatch()..start();
    _logger.log(
      ApiLogLevel.debug,
      'request',
      fields: {
        'method': method,
        'path': path,
        'queryKeys': _keysOf(query),
        'hasBody': body != null,
        'bodyKeys': body is Map ? _keysOf(body) : '-',
      },
    );

    try {
      final token = await _tokenProvider?.call();
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            if (headers != null) ...headers,
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );

      final envelope = tryParseEnvelope(response.data);
      if (envelope == null) {
        // Proxy error page / HTML / truncated body: classify by HTTP status.
        final status = response.statusCode ?? 0;
        throw ApiException(
          kind: status >= 500 ? ApiErrorKind.server : ApiErrorKind.unknown,
          code: status >= 500 ? status * 1000 + 1 : null,
          message: 'Unexpected response shape',
          httpStatus: response.statusCode,
        );
      }

      if (!isSuccessCode(envelope.code)) {
        throw ApiException(
          kind: envelope.code >= 500000
              ? ApiErrorKind.server
              : ApiErrorKind.business,
          code: envelope.code,
          message: envelope.message,
          traceId: envelope.traceId,
          httpStatus: response.statusCode,
        );
      }

      final parsed = parse(envelope.data);
      _logger.log(
        ApiLogLevel.debug,
        'response',
        fields: {
          'method': method,
          'path': path,
          'status': response.statusCode,
          'code': envelope.code,
          'traceId': envelope.traceId.isEmpty ? '-' : envelope.traceId,
          'durationMs': stopwatch.elapsedMilliseconds,
        },
      );
      return parsed;
    } on ApiException catch (error) {
      _notifyIfUnauthenticated(error, path);
      _logFailure(error, method: method, path: path, elapsed: stopwatch);
      rethrow;
    } on DioException catch (error) {
      final mapped = _mapDioException(error);
      _notifyIfUnauthenticated(mapped, path);
      _logFailure(mapped, method: method, path: path, elapsed: stopwatch);
      throw mapped;
    } on FormatException catch (error) {
      final mapped = ApiException(
        kind: ApiErrorKind.unknown,
        message: 'Malformed payload',
        cause: error,
      );
      _logFailure(mapped, method: method, path: path, elapsed: stopwatch);
      throw mapped;
    }
  }

  ApiException _mapDioException(DioException error) {
    final response = error.response;
    final envelope = tryParseEnvelope(response?.data);
    if (envelope != null) {
      return ApiException(
        kind: envelope.code >= 500000 ? ApiErrorKind.server : ApiErrorKind.business,
        code: envelope.code,
        message: envelope.message,
        traceId: envelope.traceId,
        httpStatus: response?.statusCode,
        cause: error,
      );
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        ApiException(
          kind: ApiErrorKind.timeout,
          message: 'Request timed out',
          httpStatus: response?.statusCode,
          cause: error,
        ),
      DioExceptionType.connectionError || DioExceptionType.badCertificate =>
        ApiException(
          kind: ApiErrorKind.network,
          message: 'Connection failed',
          cause: error,
        ),
      DioExceptionType.cancel => ApiException(
          kind: ApiErrorKind.canceled,
          message: 'Request canceled',
          cause: error,
        ),
      DioExceptionType.badResponse => ApiException(
          kind: (response?.statusCode ?? 0) >= 500
              ? ApiErrorKind.server
              : ApiErrorKind.unknown,
          code: response?.statusCode != null
              ? response!.statusCode! * 1000 + 1
              : null,
          message: 'Unexpected HTTP status',
          httpStatus: response?.statusCode,
          cause: error,
        ),
      DioExceptionType.unknown => ApiException(
          kind: ApiErrorKind.network,
          message: 'Network unavailable',
          cause: error,
        ),
    };
  }

  void _notifyIfUnauthenticated(ApiException error, String path) {
    if (error.isUnauthenticated &&
        path != '/auth/logout' &&
        path != '/auth/login') {
      _onUnauthenticated?.call();
    }
  }

  void _logFailure(
    ApiException error, {
    required String method,
    required String path,
    required Stopwatch elapsed,
  }) {
    _logger.log(
      error.isServer ? ApiLogLevel.error : ApiLogLevel.warn,
      'response.failed',
      fields: {
        'method': method,
        'path': path,
        'kind': error.kind.name,
        'code': error.code ?? '-',
        'status': error.httpStatus ?? '-',
        'traceId': error.traceId ?? '-',
        'durationMs': elapsed.elapsedMilliseconds,
      },
    );
  }

  static String _signature(
    String method,
    String path,
    Map<String, Object?>? query,
  ) {
    if (query == null || query.isEmpty) {
      return '$method $path';
    }
    final entries = query.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final joined = entries.map((entry) => '${entry.key}=${entry.value}').join('&');
    return '$method $path?$joined';
  }

  /// Only keys are logged — query/body values may contain customer data.
  static String _keysOf(Map<Object?, Object?>? map) {
    if (map == null || map.isEmpty) {
      return '-';
    }
    final keys = map.keys.map((key) => key.toString()).toList()..sort();
    return keys.join(',');
  }
}

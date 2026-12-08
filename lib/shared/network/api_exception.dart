import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_error_codes.dart';

/// Where the failure came from — this is what lets the UI tell the user
/// "your network is down" vs "the server is broken".
enum ApiErrorKind {
  /// No connection / DNS / socket error: the request never reached the server.
  network,

  /// Connected but too slow: still a local-side problem for the user.
  timeout,

  /// The server answered 5xx or a 5xx business code.
  server,

  /// The server answered a non-success business code (4xx).
  business,

  /// The caller aborted the request (e.g. screen disposed).
  canceled,

  /// Anything we could not classify.
  unknown,
}

/// Single error type thrown by [ApiClient]; repositories convert it to domain
/// exceptions.
class ApiException implements Exception {
  const ApiException({
    required this.kind,
    required this.message,
    this.code,
    this.httpStatus,
    this.traceId,
    this.cause,
  });

  final ApiErrorKind kind;

  /// Developer-facing text (backend `message` or transport error). Never show
  /// it directly — the UI localises [failureCode].
  final String message;

  final int? code;
  final int? httpStatus;
  final String? traceId;
  final Object? cause;

  bool get isLocalNetwork =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.timeout;

  bool get isServer => kind == ApiErrorKind.server;

  bool get isCanceled => kind == ApiErrorKind.canceled;

  bool get isUnauthenticated => failureCode == FailureCode.unauthenticated;

  FailureCode get failureCode => switch (kind) {
        ApiErrorKind.network => FailureCode.network,
        ApiErrorKind.timeout => FailureCode.timeout,
        ApiErrorKind.server => FailureCode.server,
        ApiErrorKind.canceled => FailureCode.unknown,
        ApiErrorKind.business => failureCodeForApiCode(code),
        ApiErrorKind.unknown => failureCodeForApiCode(code),
      };

  @override
  String toString() =>
      'ApiException(${kind.name}, code=$code, status=$httpStatus, traceId=$traceId)';
}

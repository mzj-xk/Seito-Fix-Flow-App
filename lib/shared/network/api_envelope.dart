import 'package:seito_fix_flow/shared/network/api_exception.dart';

/// `{ code, message, data, traceId, timestamp }` — the only response shape the
/// backend returns.
class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.code,
    required this.message,
    required this.traceId,
    required this.timestamp,
    required this.data,
  });

  final int code;
  final String message;
  final String traceId;
  final String timestamp;
  final T data;
}

/// `{ items, page, pageSize, total }`.
class Paginated<T> {
  const Paginated({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
}

/// Returns null when the payload is not an envelope (proxy error page, HTML…).
ApiEnvelope<Object?>? tryParseEnvelope(Object? json) {
  if (json is! Map<String, dynamic>) {
    return null;
  }
  final code = json['code'];
  if (code is! int || !json.containsKey('data')) {
    return null;
  }
  return ApiEnvelope<Object?>(
    code: code,
    message: json['message'] is String ? json['message'] as String : '',
    traceId: json['traceId'] is String ? json['traceId'] as String : '',
    timestamp: json['timestamp'] is String ? json['timestamp'] as String : '',
    data: json['data'],
  );
}

/// Strict parse for success payloads; throws [ApiException] on a broken shape.
ApiEnvelope<T> parseEnvelope<T>(
  Object? json,
  T Function(Object? data) parseData,
) {
  final envelope = tryParseEnvelope(json);
  if (envelope == null) {
    throw const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Unexpected response shape',
    );
  }
  return ApiEnvelope<T>(
    code: envelope.code,
    message: envelope.message,
    traceId: envelope.traceId,
    timestamp: envelope.timestamp,
    data: parseData(envelope.data),
  );
}

Paginated<T> parsePaginated<T>(
  Object? data,
  T Function(Map<String, dynamic> json) parseItem,
) {
  if (data is! Map<String, dynamic>) {
    throw const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Unexpected pagination shape',
    );
  }

  final rawItems = data['items'];
  if (rawItems is! List) {
    throw const ApiException(
      kind: ApiErrorKind.unknown,
      message: 'Unexpected pagination items',
    );
  }

  return Paginated<T>(
    items: rawItems
        .whereType<Map<String, dynamic>>()
        .map(parseItem)
        .toList(growable: false),
    page: data['page'] is int ? data['page'] as int : 1,
    pageSize: data['pageSize'] is int ? data['pageSize'] as int : rawItems.length,
    total: data['total'] is int ? data['total'] as int : rawItems.length,
  );
}

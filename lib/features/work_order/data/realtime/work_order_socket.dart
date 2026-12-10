import 'dart:async';

import 'package:seito_fix_flow/features/work_order/data/dto/work_order_dto.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

/// Exponential backoff used when the socket drops: 1s → 2s → 5s → 10s.
const List<int> workOrderSocketBackoffMs = [1000, 2000, 5000, 10000];

int workOrderReconnectDelay(int attempt) {
  final index = attempt < 0
      ? 0
      : (attempt >= workOrderSocketBackoffMs.length
          ? workOrderSocketBackoffMs.length - 1
          : attempt);
  return workOrderSocketBackoffMs[index];
}

/// Parses a `/ws` message (`{ event, data, traceId, timestamp }`).
///
/// Returns null for unknown events or malformed payloads — a bad message must
/// never crash the socket.
WorkOrderEvent? parseWorkOrderEvent(String event, Object? payload) {
  if (payload is! Map) {
    return null;
  }
  final data = payload['data'];
  if (data is! Map<String, dynamic>) {
    return null;
  }

  final type = switch (event) {
    'work_order.created' => WorkOrderEventType.created,
    'work_order.updated' => WorkOrderEventType.updated,
    _ => null,
  };
  if (type == null) {
    return null;
  }

  try {
    return WorkOrderEvent(type: type, order: WorkOrderDto.fromJson(data).toEntity());
  } on FormatException {
    return null;
  }
}

/// Temporary push channel: connects to `/ws` with the JWT and reconnects with
/// backoff. Replaced by APNs/FCM in production (see contract §8).
class WorkOrderSocket {
  WorkOrderSocket({
    required this.url,
    required TokenProvider tokenProvider,
    this.onSessionRevoked,
    ApiLogger logger = const NoopApiLogger(),
  })  : _tokenProvider = tokenProvider,
        _logger = logger;

  final String url;
  final TokenProvider _tokenProvider;
  final void Function()? onSessionRevoked;
  final ApiLogger _logger;

  final StreamController<WorkOrderEvent> _controller =
      StreamController<WorkOrderEvent>.broadcast();

  io.Socket? _socket;
  Timer? _reconnectTimer;
  int _attempt = 0;
  bool _connecting = false;
  bool _disposed = false;

  Stream<WorkOrderEvent> get events => _controller.stream;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    if (_disposed || _socket != null || _connecting) {
      return;
    }

    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      _logger.log(ApiLogLevel.warn, 'socket.noToken');
      return;
    }

    _connecting = true;
    try {
      final socket = io.io(
        url,
        io.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setAuth({'token': token})
            .build(),
      );

      socket.onConnect((_) {
        _attempt = 0;
        _logger.log(ApiLogLevel.info, 'socket.connected');
      });

      socket.on('work_order.created', (payload) => _emit('work_order.created', payload));
      socket.on('work_order.updated', (payload) => _emit('work_order.updated', payload));
      socket.on('session.revoked', (_) {
        _logger.log(ApiLogLevel.info, 'socket.sessionRevoked');
        onSessionRevoked?.call();
      });

      socket.onDisconnect((_) {
        _logger.log(ApiLogLevel.warn, 'socket.disconnected');
        _dropSocket();
        _scheduleReconnect();
      });

      socket.onConnectError((error) {
        _logger.log(ApiLogLevel.warn, 'socket.connectError', fields: {'error': '$error'});
        _dropSocket();
        _scheduleReconnect();
      });

      socket.on('auth_error', (payload) {
        _logger.log(ApiLogLevel.warn, 'socket.authError');
        _dropSocket();
      });

      _socket = socket;
      socket.connect();
    } finally {
      _connecting = false;
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _attempt = 0;
    _dropSocket();
  }

  Future<void> dispose() async {
    _disposed = true;
    disconnect();
    await _controller.close();
  }

  void _emit(String event, Object? payload) {
    final parsed = parseWorkOrderEvent(event, payload);
    if (parsed == null) {
      _logger.log(ApiLogLevel.warn, 'socket.badMessage', fields: {'event': event});
      return;
    }
    // 只记事件类型和工单号，不记客户名/地址等 PII。
    _logger.log(
      ApiLogLevel.debug,
      'socket.event',
      fields: {'type': parsed.type.name, 'jobNo': parsed.order.jobNo},
    );
    if (!_controller.isClosed) {
      _controller.add(parsed);
    }
  }

  void _scheduleReconnect() {
    if (_disposed || _reconnectTimer != null) {
      return;
    }
    final delay = workOrderReconnectDelay(_attempt);
    _attempt += 1;
    _logger.log(ApiLogLevel.info, 'socket.reconnectScheduled', fields: {'delayMs': delay});
    _reconnectTimer = Timer(Duration(milliseconds: delay), () {
      _reconnectTimer = null;
      unawaited(connect());
    });
  }

  void _dropSocket() {
    final socket = _socket;
    _socket = null;
    socket?.dispose();
  }
}

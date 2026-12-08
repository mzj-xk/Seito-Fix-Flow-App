import 'dart:async';

import 'package:seito_fix_flow/features/work_order/data/dto/work_order_history_dto.dart';
import 'package:seito_fix_flow/features/work_order/data/dto/work_order_dto.dart';
import 'package:seito_fix_flow/features/work_order/data/realtime/work_order_socket.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_event.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_envelope.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';

class HttpWorkOrderRepository implements WorkOrderRepository {
  HttpWorkOrderRepository({
    required ApiClient api,
    WorkOrderSocket? socket,
  })  : _api = api,
        _socket = socket;

  /// Backend caps `pageSize` at 100; the app shows one flat list.
  static const _pageSize = 100;

  final ApiClient _api;
  final WorkOrderSocket? _socket;

  @override
  Future<List<WorkOrderHistoryItem>> loadHistory(String orderId) async {
    try {
      final items = await _api.get<List<WorkOrderHistoryItem>>(
        '/work-orders/$orderId/history',
        parse: (data) {
          if (data is! List) {
            throw const FormatException('Malformed history payload');
          }
          return data
              .whereType<Map<String, dynamic>>()
              .map((json) => WorkOrderHistoryDto.fromJson(json).toEntity())
              .toList(growable: false);
        },
      );
      return items;
    } on ApiException catch (error) {
      throw WorkOrderException(Failure(error.failureCode));
    } on FormatException {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }

  @override
  Stream<WorkOrderEvent> watchChanges() {
    final socket = _socket;
    if (socket == null) {
      return const Stream<WorkOrderEvent>.empty();
    }
    // Lazily connect on the first listener (i.e. after login).
    unawaited(socket.connect());
    return socket.events;
  }

  @override
  Future<List<WorkOrder>> loadWorkOrders() async {
    try {
      final page = await _api.get<Paginated<WorkOrderDto>>(
        '/work-orders',
        query: {'page': 1, 'pageSize': _pageSize},
        parse: (data) => parsePaginated(data, WorkOrderDto.fromJson),
      );
      return page.items.map((dto) => dto.toEntity()).toList(growable: false);
    } on ApiException catch (error) {
      throw WorkOrderException(Failure(error.failureCode));
    } on FormatException {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }

  @override
  Future<WorkOrder> findById(String orderId) async {
    try {
      final dto = await _api.get<WorkOrderDto>(
        '/work-orders/$orderId',
        parse: (data) {
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Malformed work order payload');
          }
          return WorkOrderDto.fromJson(data);
        },
      );
      return dto.toEntity();
    } on ApiException catch (error) {
      throw WorkOrderException(Failure(error.failureCode));
    } on FormatException {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }

  /// Applies one state-machine action via `PATCH /work-orders/:id/status`.
  /// The server validates the transition (409002) and appends the audit row.
  @override
  Future<WorkOrder> updateStatus({
    required String orderId,
    required WorkOrderAction action,
  }) async {
    try {
      final dto = await _api.patch<WorkOrderDto>(
        '/work-orders/$orderId/status',
        body: {'action': action.name},
        parse: (data) {
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Malformed work order payload');
          }
          return WorkOrderDto.fromJson(data);
        },
      );
      return dto.toEntity();
    } on ApiException catch (error) {
      throw WorkOrderException(Failure(error.failureCode));
    } on FormatException {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }
}

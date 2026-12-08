import 'package:seito_fix_flow/features/work_order/data/dto/work_order_dto.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';
import 'package:seito_fix_flow/shared/network/api_client.dart';
import 'package:seito_fix_flow/shared/network/api_envelope.dart';
import 'package:seito_fix_flow/shared/network/api_exception.dart';
import 'package:seito_fix_flow/shared/network/api_logger.dart';

class HttpWorkOrderRepository implements WorkOrderRepository {
  HttpWorkOrderRepository({
    required ApiClient api,
    ApiLogger logger = const NoopApiLogger(),
  })  : _api = api,
        _logger = logger;

  /// Backend caps `pageSize` at 100; the app shows one flat list.
  static const _pageSize = 100;

  final ApiClient _api;
  final ApiLogger _logger;

  /// Status changes are kept locally until the backend exposes
  /// `PATCH /api/work-orders/:id/status` (see `TODO(api)` below).
  final Map<String, WorkOrderStatus> _localStatusOverrides = {};

  @override
  Future<List<WorkOrder>> loadWorkOrders() async {
    try {
      final page = await _api.get<Paginated<WorkOrderDto>>(
        '/work-orders',
        query: {'page': 1, 'pageSize': _pageSize},
        parse: (data) => parsePaginated(data, WorkOrderDto.fromJson),
      );
      return page.items
          .map((dto) => _applyOverride(dto.toEntity()))
          .toList(growable: false);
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
      return _applyOverride(dto.toEntity());
    } on ApiException catch (error) {
      throw WorkOrderException(Failure(error.failureCode));
    } on FormatException {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }

  /// TODO(api): the backend has no `PATCH /work-orders/:id/status` yet.
  /// Until it lands, the transition is applied **in memory only** so the App
  /// flow stays usable; it is logged as `localOnly` and lost on reload.
  /// Replace this with the API call once the endpoint exists.
  @override
  Future<WorkOrder> updateStatus({
    required String orderId,
    required WorkOrderStatus status,
  }) async {
    _logger.log(
      ApiLogLevel.warn,
      'workOrder.status.localOnly',
      fields: {'orderId': orderId, 'to': status.name},
    );
    _localStatusOverrides[orderId] = status;
    return findById(orderId);
  }

  WorkOrder _applyOverride(WorkOrder order) {
    final override = _localStatusOverrides[order.id];
    return override == null ? order : order.copyWith(status: override);
  }
}

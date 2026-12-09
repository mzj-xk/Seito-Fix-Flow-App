import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_filter.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_list_state.dart';
import '../../../support/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_orders.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

class _FailingWorkOrderRepository extends FakeWorkOrderRepository {
  _FailingWorkOrderRepository() : super(delay: Duration.zero);

  @override
  Future<List<WorkOrder>> loadWorkOrders() async {
    throw const WorkOrderException(Failure(FailureCode.unknown));
  }
}

final _orders = [
  WorkOrder(
    id: '1',
    jobNo: 'WO-1',
    customerName: 'A',
    contactName: 'Mr. A',
    contactPhone: '+852 9000 0001',
    address: 'Address A',
    status: WorkOrderStatus.pending,
    priority: WorkOrderPriority.normal,
    scheduledAt: DateTime(2026, 1, 1),
    summary: 'Issue A',
  ),
  WorkOrder(
    id: '2',
    jobNo: 'WO-2',
    customerName: 'B',
    contactName: 'Ms. B',
    contactPhone: '+852 9000 0002',
    address: 'Address B',
    status: WorkOrderStatus.accepted,
    priority: WorkOrderPriority.normal,
    scheduledAt: DateTime(2026, 1, 2),
    summary: 'Issue B',
  ),
];

void main() {
  late LoadWorkOrders load;

  setUp(() {
    load = LoadWorkOrders(
      FakeWorkOrderRepository(delay: Duration.zero),
    );
  });

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should emit loading then loaded when started',
    build: () => WorkOrderListBloc(loadWorkOrders: load),
    act: (bloc) => bloc.add(const WorkOrderListStarted()),
    expect: () => [
      isA<WorkOrderListLoading>(),
      isA<WorkOrderListLoaded>()
          .having((state) => state.orders.length, 'orders.length', 8),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should filter to pending orders',
    build: () => WorkOrderListBloc(loadWorkOrders: load),
    seed: () => WorkOrderListLoaded(orders: _orders),
    act: (bloc) => bloc.add(
      const WorkOrderListFilterChanged(WorkOrderFilter.pending),
    ),
    expect: () => [
      isA<WorkOrderListLoaded>()
          .having((state) => state.filter, 'filter', WorkOrderFilter.pending)
          .having((state) => state.visibleOrders.length, 'visible', 1)
          .having(
            (state) => state.visibleOrders.single.jobNo,
            'jobNo',
            'WO-1',
          ),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should filter by keyword across job number, customer and address',
    build: () => WorkOrderListBloc(loadWorkOrders: load),
    seed: () => WorkOrderListLoaded(orders: _orders),
    act: (bloc) => bloc.add(const WorkOrderListKeywordChanged('WO-2')),
    expect: () => [
      isA<WorkOrderListLoaded>()
          .having((state) => state.keyword, 'keyword', 'WO-2')
          .having((state) => state.visibleOrders.length, 'visible', 1)
          .having(
            (state) => state.visibleOrders.single.jobNo,
            'jobNo',
            'WO-2',
          ),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should emit refreshing then loaded on refresh',
    build: () => WorkOrderListBloc(loadWorkOrders: load),
    seed: () => WorkOrderListLoaded(orders: _orders),
    act: (bloc) => bloc.add(const WorkOrderListRefreshed()),
    expect: () => [
      isA<WorkOrderListLoaded>()
          .having((state) => state.isRefreshing, 'isRefreshing', true),
      isA<WorkOrderListLoaded>()
          .having((state) => state.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should drop duplicate started events while loading',
    build: () => WorkOrderListBloc(
      loadWorkOrders: LoadWorkOrders(
        FakeWorkOrderRepository(
          delay: const Duration(milliseconds: 20),
        ),
      ),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderListStarted())
      ..add(const WorkOrderListStarted()),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<WorkOrderListLoading>(),
      isA<WorkOrderListLoaded>(),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should drop duplicate refresh events',
    build: () => WorkOrderListBloc(
      loadWorkOrders: LoadWorkOrders(
        FakeWorkOrderRepository(
          delay: const Duration(milliseconds: 20),
        ),
      ),
    ),
    seed: () => WorkOrderListLoaded(orders: _orders),
    act: (bloc) => bloc
      ..add(const WorkOrderListRefreshed())
      ..add(const WorkOrderListRefreshed()),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<WorkOrderListLoaded>()
          .having((state) => state.isRefreshing, 'isRefreshing', true),
      isA<WorkOrderListLoaded>()
          .having((state) => state.isRefreshing, 'isRefreshing', false),
    ],
  );

  blocTest<WorkOrderListBloc, WorkOrderListState>(
    'should emit failure when loading fails',
    build: () => WorkOrderListBloc(
      loadWorkOrders: LoadWorkOrders(_FailingWorkOrderRepository()),
    ),
    act: (bloc) => bloc.add(const WorkOrderListStarted()),
    expect: () => [
      isA<WorkOrderListLoading>(),
      isA<WorkOrderListFailure>().having(
        (state) => state.failure.code,
        'failure.code',
        FailureCode.unknown,
      ),
    ],
  );
}

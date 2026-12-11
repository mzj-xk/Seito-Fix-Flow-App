import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_bloc.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_event.dart';
import 'package:seito_fix_flow/features/work_order/bloc/work_order_detail_state.dart';
import '../../../support/fake_work_order_repository.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_asset.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_part.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/advance_work_order.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/load_work_order_history.dart';
import 'package:seito_fix_flow/features/work_order/domain/usecases/upload_work_order_media.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

void main() {
  late FakeWorkOrderRepository repository;
  late AdvanceWorkOrder advance;
  late WorkOrder pending;
  late WorkOrder enRoute;

  setUp(() async {
    repository = FakeWorkOrderRepository(delay: Duration.zero);
    advance = AdvanceWorkOrder(repository);
    pending = await repository.findById('1');
    enRoute = await repository.findById('4');
  });

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should advance the order when the primary action succeeds',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: advance,
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) =>
        bloc.add(const WorkOrderActionPressed(WorkOrderAction.accept)),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.isSubmitting,
        'isSubmitting',
        true,
      ),
      isA<WorkOrderDetailState>().having(
        (state) => state.order.status,
        'status',
        WorkOrderStatus.accepted,
      ),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should emit failure and keep the order when the action is illegal',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: advance,
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) =>
        bloc.add(const WorkOrderActionPressed(WorkOrderAction.depart)),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.isSubmitting,
        'isSubmitting',
        true,
      ),
      isA<WorkOrderDetailState>()
          .having(
            (state) => state.order.status,
            'status',
            WorkOrderStatus.pending,
          )
          .having(
            (state) => state.failure?.code,
            'failure.code',
            FailureCode.illegalTransition,
          ),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'should drop duplicate actions while submitting',
    build: () => WorkOrderDetailBloc(
      order: pending,
      advanceWorkOrder: AdvanceWorkOrder(
        FakeWorkOrderRepository(delay: const Duration(milliseconds: 20)),
      ),
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderActionPressed(WorkOrderAction.accept))
      ..add(const WorkOrderActionPressed(WorkOrderAction.accept)),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.isSubmitting,
        'isSubmitting',
        true,
      ),
      isA<WorkOrderDetailState>().having(
        (state) => state.order.status,
        'status',
        WorkOrderStatus.accepted,
      ),
    ],
  );

  test('loads the status history into the state', () async {
    final historyRepository = _HistoryRepository([
      WorkOrderHistoryItem(
        id: 'h-1',
        fromStatus: WorkOrderStatus.pending,
        toStatus: WorkOrderStatus.accepted,
        action: 'accept',
        operatorId: 'u-1',
        operatorName: 'Mike Mai',
        createdAt: DateTime(2026, 12, 8, 10, 52),
      ),
    ]);

    final bloc = WorkOrderDetailBloc(
      order: (await repository.findById('1')),
      advanceWorkOrder: AdvanceWorkOrder(repository),
      uploadMedia: UploadWorkOrderMedia(repository),
      loadHistory: LoadWorkOrderHistory(historyRepository),
    );

    bloc.add(const WorkOrderDetailHistoryRequested());
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.isHistoryLoading, isFalse);
    expect(bloc.state.history, hasLength(1));
    expect(bloc.state.history.first.action, 'accept');
    expect(bloc.state.history.first.operatorName, 'Mike Mai');

    await bloc.close();
  });

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'asks for an arrival photo instead of calling the server',
    build: () => WorkOrderDetailBloc(
      order: enRoute,
      advanceWorkOrder: advance,
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) =>
        bloc.add(const WorkOrderActionPressed(WorkOrderAction.arrive)),
    expect: () => [
      isA<WorkOrderDetailState>()
          .having(
            (state) => state.photoRequest?.scene,
            'scene',
            MediaScene.arrive,
          )
          .having(
            (state) => state.order.status,
            'status',
            WorkOrderStatus.enRoute,
          )
          .having((state) => state.isSubmitting, 'isSubmitting', isFalse),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'uploads the photo before advancing the order',
    build: () => WorkOrderDetailBloc(
      order: enRoute,
      advanceWorkOrder: advance,
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderActionPressed(WorkOrderAction.arrive))
      ..add(
        WorkOrderPhotoCaptured(
          bytes: Uint8List.fromList([1, 2, 3]),
          capturedAt: DateTime(2026, 12, 8, 15, 44, 32),
        ),
      ),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.photoRequest?.scene,
        'scene',
        MediaScene.arrive,
      ),
      isA<WorkOrderDetailState>()
          .having((state) => state.isSubmitting, 'isSubmitting', isTrue)
          .having((state) => state.photoRequest, 'photoRequest', isNull),
      isA<WorkOrderDetailState>().having(
        (state) => state.order.status,
        'status',
        WorkOrderStatus.onSite,
      ),
    ],
    verify: (_) {
      expect(repository.uploadedMedia, hasLength(1));
      expect(repository.uploadedMedia.single.scene, MediaScene.arrive);
    },
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'keeps the order unchanged when the upload fails',
    build: () => WorkOrderDetailBloc(
      order: enRoute,
      advanceWorkOrder: AdvanceWorkOrder(_FailingUploadRepository()),
      uploadMedia: UploadWorkOrderMedia(_FailingUploadRepository()),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderActionPressed(WorkOrderAction.arrive))
      ..add(
        WorkOrderPhotoCaptured(
          bytes: Uint8List.fromList([1]),
          capturedAt: DateTime(2026, 12, 8, 15, 44, 32),
        ),
      ),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.photoRequest?.scene,
        'scene',
        MediaScene.arrive,
      ),
      isA<WorkOrderDetailState>().having(
        (state) => state.isSubmitting,
        'isSubmitting',
        isTrue,
      ),
      isA<WorkOrderDetailState>()
          .having(
            (state) => state.order.status,
            'status',
            WorkOrderStatus.enRoute,
          )
          .having(
            (state) => state.failure?.code,
            'failure.code',
            FailureCode.network,
          ),
    ],
  );

  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'clears the photo request when the engineer cancels',
    build: () => WorkOrderDetailBloc(
      order: enRoute,
      advanceWorkOrder: advance,
      uploadMedia: UploadWorkOrderMedia(repository),
    ),
    act: (bloc) => bloc
      ..add(const WorkOrderActionPressed(WorkOrderAction.arrive))
      ..add(const WorkOrderPhotoCancelled()),
    expect: () => [
      isA<WorkOrderDetailState>().having(
        (state) => state.photoRequest?.scene,
        'scene',
        MediaScene.arrive,
      ),
      isA<WorkOrderDetailState>().having(
        (state) => state.photoRequest,
        'photoRequest',
        isNull,
      ),
    ],
  );
  blocTest<WorkOrderDetailBloc, WorkOrderDetailState>(
    'requires parts confirmation before departure',
    build: () {
      final acceptedWithParts = WorkOrder(
        id: pending.id,
        jobNo: pending.jobNo,
        customerName: pending.customerName,
        contactName: pending.contactName,
        contactPhone: pending.contactPhone,
        address: pending.address,
        status: WorkOrderStatus.accepted,
        priority: pending.priority,
        scheduledAt: pending.scheduledAt,
        summary: pending.summary,
        parts: const [
          WorkOrderPart(
            partId: 'p-1',
            partNo: 'K404-00007A',
            nameEn: 'Thermal print head',
            nameZhCn: '热敏打印头',
            nameZhTw: '熱敏打印頭',
            quantity: 1,
            unit: 'pcs',
            unitPriceHkd: 100,
            unitPriceCny: 90,
            lineTotalHkd: 100,
            lineTotalCny: 90,
          ),
        ],
      );
      return WorkOrderDetailBloc(
        order: acceptedWithParts,
        advanceWorkOrder: advance,
        uploadMedia: UploadWorkOrderMedia(repository),
      );
    },
    act: (bloc) =>
        bloc.add(const WorkOrderActionPressed(WorkOrderAction.depart)),
    expect: () => [
      isA<WorkOrderDetailState>()
          .having(
            (state) => state.partsConfirmationRequested,
            'partsConfirmationRequested',
            true,
          )
          .having((state) => state.isSubmitting, 'isSubmitting', false),
    ],
  );
}

class _FailingUploadRepository extends FakeWorkOrderRepository {
  _FailingUploadRepository() : super(delay: Duration.zero);

  @override
  Future<MediaAsset> uploadMedia({
    required String orderId,
    required MediaScene scene,
    required Uint8List bytes,
    required DateTime capturedAt,
    String mimeType = 'image/png',
  }) async {
    throw const WorkOrderException(Failure(FailureCode.network));
  }
}

class _HistoryRepository extends FakeWorkOrderRepository {
  _HistoryRepository(this.items) : super(delay: Duration.zero);

  final List<WorkOrderHistoryItem> items;

  @override
  Future<List<WorkOrderHistoryItem>> loadHistory(String orderId) async => items;
}

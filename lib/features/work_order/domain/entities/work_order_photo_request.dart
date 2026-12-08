import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

/// Photo the server will require before [action] is accepted.
class WorkOrderPhotoRequest extends Equatable {
  const WorkOrderPhotoRequest({required this.action, required this.scene});

  final WorkOrderAction action;
  final MediaScene scene;

  @override
  List<Object?> get props => [action, scene];
}

/// Maps state-machine actions to the evidence photo they require.
class WorkOrderPhotoPolicy {
  const WorkOrderPhotoPolicy._();

  static MediaScene? sceneFor(WorkOrderAction action) => switch (action) {
    WorkOrderAction.arrive => MediaScene.arrive,
    WorkOrderAction.startRepair => MediaScene.fault,
    WorkOrderAction.submitForConfirm => MediaScene.complete,
    _ => null,
  };

  static bool requiresPhoto(WorkOrderAction action) => sceneFor(action) != null;
}

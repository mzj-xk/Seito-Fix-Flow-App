import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/work_order_photo_request.dart';
import 'package:seito_fix_flow/features/work_order/domain/state_machine/work_order_action.dart';

void main() {
  test('maps the three on-site actions to their evidence scene', () {
    expect(
      WorkOrderPhotoPolicy.sceneFor(WorkOrderAction.arrive),
      MediaScene.arrive,
    );
    expect(
      WorkOrderPhotoPolicy.sceneFor(WorkOrderAction.startRepair),
      MediaScene.fault,
    );
    expect(
      WorkOrderPhotoPolicy.sceneFor(WorkOrderAction.submitForConfirm),
      MediaScene.complete,
    );
  });

  test('other actions never require a photo', () {
    for (final action in WorkOrderAction.values) {
      final expected = switch (action) {
        WorkOrderAction.arrive ||
        WorkOrderAction.startRepair ||
        WorkOrderAction.submitForConfirm => isTrue,
        _ => isFalse,
      };
      expect(
        WorkOrderPhotoPolicy.requiresPhoto(action),
        expected,
        reason: action.name,
      );
    }
  });
}

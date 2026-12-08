import 'dart:typed_data';

import 'package:seito_fix_flow/features/work_order/domain/entities/media_asset.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';
import 'package:seito_fix_flow/features/work_order/domain/failures/work_order_exception.dart';
import 'package:seito_fix_flow/features/work_order/domain/repositories/work_order_repository.dart';
import 'package:seito_fix_flow/shared/error/failure.dart';

/// Uploads one evidence photo; the server hashes it and dedupes retries.
class UploadWorkOrderMedia {
  const UploadWorkOrderMedia(this._repository);

  final WorkOrderRepository _repository;

  Future<MediaAsset> call({
    required String orderId,
    required MediaScene scene,
    required Uint8List bytes,
    required DateTime capturedAt,
    String mimeType = 'image/png',
  }) async {
    try {
      return await _repository.uploadMedia(
        orderId: orderId,
        scene: scene,
        bytes: bytes,
        capturedAt: capturedAt,
        mimeType: mimeType,
      );
    } on WorkOrderException {
      rethrow;
    } catch (_) {
      throw const WorkOrderException(Failure(FailureCode.unknown));
    }
  }
}

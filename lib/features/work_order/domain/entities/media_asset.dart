import 'package:equatable/equatable.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';

/// A photo already stored on the server.
class MediaAsset extends Equatable {
  const MediaAsset({
    required this.id,
    required this.workOrderId,
    required this.scene,
    required this.url,
    required this.capturedAt,
  });

  final String id;
  final String workOrderId;
  final MediaScene scene;

  /// Server-relative path, e.g. `/api/static/media/<uuid>.png`.
  final String url;
  final DateTime capturedAt;

  @override
  List<Object?> get props => [id, workOrderId, scene, url, capturedAt];
}

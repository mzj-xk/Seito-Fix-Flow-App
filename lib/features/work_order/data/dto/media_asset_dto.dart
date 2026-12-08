import 'package:seito_fix_flow/features/work_order/domain/entities/media_asset.dart';
import 'package:seito_fix_flow/features/work_order/domain/entities/media_scene.dart';

/// Backend `media_asset` payload.
class MediaAssetDto {
  const MediaAssetDto({
    required this.id,
    required this.workOrderId,
    required this.scene,
    required this.url,
    required this.capturedAt,
  });

  factory MediaAssetDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final workOrderId = json['workOrderId'];
    final scene = json['scene'];
    final url = json['url'];
    final capturedAt = json['capturedAt'];
    if (id is! String ||
        workOrderId is! String ||
        scene is! String ||
        url is! String ||
        capturedAt is! String) {
      throw const FormatException('Malformed media payload');
    }
    return MediaAssetDto(
      id: id,
      workOrderId: workOrderId,
      scene: _sceneFrom(scene),
      url: url,
      capturedAt: DateTime.parse(capturedAt).toLocal(),
    );
  }

  final String id;
  final String workOrderId;
  final MediaScene scene;
  final String url;
  final DateTime capturedAt;

  MediaAsset toEntity() => MediaAsset(
    id: id,
    workOrderId: workOrderId,
    scene: scene,
    url: url,
    capturedAt: capturedAt,
  );

  static MediaScene _sceneFrom(String value) => switch (value) {
    'arrive' => MediaScene.arrive,
    'fault' => MediaScene.fault,
    'complete' => MediaScene.complete,
    _ => throw FormatException('Unknown media scene: $value'),
  };
}

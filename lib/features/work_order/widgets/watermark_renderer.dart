import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:intl/intl.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_color_resolver.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_style.dart';

class WatermarkRenderException implements Exception {
  const WatermarkRenderException(this.message);

  final String message;

  @override
  String toString() => 'WatermarkRenderException: $message';
}

/// Bakes the evidence watermark into the captured photo.
///
/// Watermark content is deliberately language-neutral (no i18n, no labels):
/// line 1 = job number + employee code, line 2 = local `yyyy-MM-dd HH:mm:ss`.
class WatermarkRenderer {
  const WatermarkRenderer._();

  static const int maxSide = 1280;
  static const String _timePattern = 'yyyy-MM-dd HH:mm:ss';

  static Future<Uint8List> render({
    required Uint8List source,
    required String jobNo,
    required String operatorId,
    required DateTime capturedAt,
    int maxSide = maxSide,
  }) async {
    final sample = await _decode(source, targetWidth: 256);
    final sampleData = await sample.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );
    final style = sampleData == null
        ? WatermarkStyle.preview
        : WatermarkColorResolver.resolveFromRgba(
            sampleData.buffer.asUint8List(),
            sample.width,
            sample.height,
          );
    sample.dispose();

    final image = await _decode(source);
    final scale = math.min(1.0, maxSide / math.max(image.width, image.height));
    final width = math.max(1, (image.width * scale).round());
    final height = math.max(1, (image.height * scale).round());

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final destination = ui.Rect.fromLTWH(
      0,
      0,
      width.toDouble(),
      height.toDouble(),
    );
    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      destination,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );

    final padding = math.max(16.0, width * 0.025);
    final fontSize = (width * 0.035).clamp(18.0, 44.0);
    final textStyle = TextStyle(
      color: style.text,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.25,
    );

    final identity = [
      jobNo,
      operatorId,
    ].where((part) => part.trim().isNotEmpty).join('  ');
    final timestamp = DateFormat(_timePattern).format(capturedAt.toLocal());

    final identityPainter = TextPainter(
      text: TextSpan(text: identity, style: textStyle),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: width - padding * 2);
    final timePainter = TextPainter(
      text: TextSpan(text: timestamp, style: textStyle),
      textDirection: ui.TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: width - padding * 2);

    final lineGap = fontSize * 0.25;
    final bandHeight =
        identityPainter.height + timePainter.height + lineGap + padding * 2;
    final bandTop = height - bandHeight;

    canvas.drawRect(
      ui.Rect.fromLTWH(0, bandTop, width.toDouble(), bandHeight),
      ui.Paint()..color = style.scrim,
    );

    final textTop = bandTop + padding;
    identityPainter.paint(canvas, ui.Offset(padding, textTop));
    timePainter.paint(
      canvas,
      ui.Offset(padding, textTop + identityPainter.height + lineGap),
    );

    final picture = recorder.endRecording();
    final rendered = await picture.toImage(width, height);
    final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    rendered.dispose();

    if (data == null) {
      throw const WatermarkRenderException('Failed to encode PNG');
    }
    return data.buffer.asUint8List();
  }

  static Future<ui.Image> _decode(Uint8List bytes, {int? targetWidth}) async {
    try {
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: targetWidth,
      );
      final frame = await codec.getNextFrame();
      codec.dispose();
      return frame.image;
    } catch (_) {
      throw const WatermarkRenderException('Unsupported image data');
    }
  }
}

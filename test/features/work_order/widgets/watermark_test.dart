import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_color_resolver.dart';
import 'package:seito_fix_flow/features/work_order/widgets/watermark_renderer.dart';

Uint8List _solidRgba(int r, int g, int b, {int width = 64, int height = 64}) {
  final bytes = Uint8List(width * height * 4);
  for (var i = 0; i < width * height; i += 1) {
    final offset = i * 4;
    bytes[offset] = r;
    bytes[offset + 1] = g;
    bytes[offset + 2] = b;
    bytes[offset + 3] = 255;
  }
  return bytes;
}

Future<Uint8List> _solidPng(int width, int height, ui.Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WatermarkColorResolver', () {
    test('uses white text on dark photos', () {
      final style = WatermarkColorResolver.resolveFromRgba(
        _solidRgba(12, 12, 12),
        64,
        64,
      );

      expect(style.text, const ui.Color(0xFFFFFFFF));
      expect(style.contrastRatio, greaterThanOrEqualTo(4.5));
    });

    test('uses black text on bright photos', () {
      final style = WatermarkColorResolver.resolveFromRgba(
        _solidRgba(245, 245, 245),
        64,
        64,
      );

      expect(style.text, const ui.Color(0xFF000000));
      expect(style.contrastRatio, greaterThanOrEqualTo(4.5));
    });

    test('keeps the worst case readable on a busy band', () {
      const width = 64;
      const height = 64;
      final bytes = Uint8List(width * height * 4);
      for (var y = 0; y < height; y += 1) {
        for (var x = 0; x < width; x += 1) {
          final bright = x < width ~/ 2;
          final value = bright ? 255 : 0;
          final offset = (y * width + x) * 4;
          bytes[offset] = value;
          bytes[offset + 1] = value;
          bytes[offset + 2] = value;
          bytes[offset + 3] = 255;
        }
      }

      final style = WatermarkColorResolver.resolveFromRgba(
        bytes,
        width,
        height,
      );

      expect(style.contrastRatio, greaterThanOrEqualTo(4.5));
    });

    test('falls back safely for malformed pixel data', () {
      final style = WatermarkColorResolver.resolveFromRgba(Uint8List(0), 0, 0);

      expect(style.text, const ui.Color(0xFFFFFFFF));
    });
  });

  group('WatermarkRenderer', () {
    test('bakes the watermark and caps the long side at 1280', () async {
      final source = await _solidPng(2000, 1000, const ui.Color(0xFF333333));

      final rendered = await WatermarkRenderer.render(
        source: source,
        jobNo: 'WO-2026-001',
        operatorId: '0088001',
        capturedAt: DateTime(2026, 12, 8, 15, 44, 32),
      );

      final codec = await ui.instantiateImageCodec(rendered);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 1280);
      expect(frame.image.height, 640);
      codec.dispose();
      frame.image.dispose();
    });

    test('rejects bytes that are not an image', () async {
      await expectLater(
        WatermarkRenderer.render(
          source: Uint8List.fromList([1, 2, 3]),
          jobNo: 'WO-2026-001',
          operatorId: '0088001',
          capturedAt: DateTime(2026, 12, 8),
        ),
        throwsA(isA<WatermarkRenderException>()),
      );
    });
  });
}

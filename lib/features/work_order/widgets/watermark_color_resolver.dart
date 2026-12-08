import 'dart:math' as math;
import 'dart:typed_data';

import 'package:seito_fix_flow/features/work_order/widgets/watermark_style.dart';
import 'package:seito_fix_flow/shared/theme/app_palette.dart';

/// Picks watermark colours from the pixels the band will cover.
///
/// Algorithm:
/// 1. sample the bottom band and compute sRGB averages plus p10/p90 luminance;
/// 2. score two candidates: white text on a black scrim, black text on a white
///    scrim; worst-case contrast uses p90 (dark scrim) / p10 (light scrim);
/// 3. raise the scrim opacity until the worst-case contrast reaches 4.5:1.
///
/// This keeps the watermark readable on both dark and bright photos instead of
/// hard-coding white text.
class WatermarkColorResolver {
  const WatermarkColorResolver._();

  static const double minContrast = 4.5;
  static const double startOpacity = 0.45;
  static const double maxOpacity = 0.80;
  static const double opacityStep = 0.05;

  static WatermarkStyle resolveFromRgba(
    Uint8List rgba,
    int width,
    int height, {
    double bandFraction = 0.22,
  }) {
    if (width <= 0 || height <= 0 || rgba.length < width * height * 4) {
      return WatermarkStyle.preview;
    }

    final bandTop = (height * (1 - bandFraction)).floor().clamp(0, height - 1);
    final luminances = <double>[];
    var sumR = 0.0;
    var sumG = 0.0;
    var sumB = 0.0;
    var samples = 0;

    for (var y = bandTop; y < height; y += 2) {
      for (var x = 0; x < width; x += 2) {
        final offset = (y * width + x) * 4;
        final r = rgba[offset] / 255;
        final g = rgba[offset + 1] / 255;
        final b = rgba[offset + 2] / 255;
        sumR += r;
        sumG += g;
        sumB += b;
        luminances.add(_luminance(r, g, b));
        samples += 1;
      }
    }

    if (samples == 0) {
      return WatermarkStyle.preview;
    }

    luminances.sort();
    final p10 = luminances[(luminances.length * 0.10).floor()];
    final p90 =
        luminances[math.min(
          luminances.length - 1,
          (luminances.length * 0.90).floor(),
        )];
    final avgR = sumR / samples;
    final avgG = sumG / samples;
    final avgB = sumB / samples;

    final dark = _bestCandidate(
      average: [avgR, avgG, avgB],
      extremeLuminance: p90,
      darkScrim: true,
    );
    final light = _bestCandidate(
      average: [avgR, avgG, avgB],
      extremeLuminance: p10,
      darkScrim: false,
    );

    return dark.contrastRatio >= light.contrastRatio ? dark : light;
  }

  static WatermarkStyle _bestCandidate({
    required List<double> average,
    required double extremeLuminance,
    required bool darkScrim,
  }) {
    var opacity = startOpacity;
    var best = _score(average, extremeLuminance, opacity, darkScrim);
    while (best.contrastRatio < minContrast && opacity < maxOpacity) {
      opacity = math.min(maxOpacity, opacity + opacityStep);
      final candidate = _score(average, extremeLuminance, opacity, darkScrim);
      if (candidate.contrastRatio > best.contrastRatio) {
        best = candidate;
      }
    }
    return best;
  }

  static WatermarkStyle _score(
    List<double> average,
    double extremeLuminance,
    double opacity,
    bool darkScrim,
  ) {
    final scrim = darkScrim
        ? AppPalette.black.withValues(alpha: opacity)
        : AppPalette.white.withValues(alpha: opacity);

    // Composite in sRGB, then compare the worst-case region.
    final r = darkScrim
        ? average[0] * (1 - opacity)
        : average[0] * (1 - opacity) + opacity;
    final g = darkScrim
        ? average[1] * (1 - opacity)
        : average[1] * (1 - opacity) + opacity;
    final b = darkScrim
        ? average[2] * (1 - opacity)
        : average[2] * (1 - opacity) + opacity;
    final averageLuminance = _luminance(r, g, b);
    final backgroundLuminance = darkScrim
        ? math.max(averageLuminance, extremeLuminance * (1 - opacity))
        : math.min(
            averageLuminance,
            extremeLuminance * (1 - opacity) + opacity,
          );

    final textLuminance = darkScrim ? 1.0 : 0.0;
    final contrast =
        (math.max(textLuminance, backgroundLuminance) + 0.05) /
        (math.min(textLuminance, backgroundLuminance) + 0.05);

    return WatermarkStyle(
      scrim: scrim,
      text: darkScrim ? AppPalette.white : AppPalette.black,
      contrastRatio: contrast,
    );
  }

  static double _luminance(double r, double g, double b) =>
      0.2126 * _linear(r) + 0.7152 * _linear(g) + 0.0722 * _linear(b);

  static double _linear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

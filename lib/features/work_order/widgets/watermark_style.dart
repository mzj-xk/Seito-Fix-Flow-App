import 'dart:ui';

import 'package:seito_fix_flow/shared/theme/app_palette.dart';

/// Colours chosen for the watermark so it stays readable on the photo.
class WatermarkStyle {
  const WatermarkStyle({
    required this.scrim,
    required this.text,
    required this.contrastRatio,
  });

  /// Semi-transparent band behind the text.
  final Color scrim;

  /// Text colour with the best worst-case contrast against the band.
  final Color text;

  /// WCAG contrast ratio (>= 4.5 for normal text).
  final double contrastRatio;

  /// Live preview cannot sample the camera texture, so use a safe default.
  static const preview = WatermarkStyle(
    scrim: AppPalette.watermarkScrim,
    text: AppPalette.white,
    contrastRatio: 4.5,
  );
}

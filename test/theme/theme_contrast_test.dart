import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seito_fix_flow/shared/theme/app_theme_colors.dart';

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('light theme contrast', () {
    final colors = AppThemeColors.light;

    test('body and secondary text meet 4.5:1 on surface', () {
      expect(
        _contrast(colors.textPrimary, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textRegular, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textSecondary, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textPlaceholder, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('primary actions keep white labels readable', () {
      expect(
        _contrast(colors.textInverse, colors.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textInverse, colors.primaryPressed),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('status text meets 4.5:1 on its 10% tint', () {
      for (final color in [
        colors.primary,
        colors.success,
        colors.warning,
        colors.danger,
        colors.info,
      ]) {
        final tint = Color.alphaBlend(
          color.withValues(alpha: 0.10),
          colors.surface,
        );
        expect(_contrast(color, tint), greaterThanOrEqualTo(4.5));
      }
    });
  });

  group('dark theme contrast', () {
    final colors = AppThemeColors.dark;

    test('text and primary actions stay readable', () {
      expect(
        _contrast(colors.textPrimary, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textSecondary, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(colors.textInverse, colors.primary),
        greaterThanOrEqualTo(4.5),
      );
    });
  });
}

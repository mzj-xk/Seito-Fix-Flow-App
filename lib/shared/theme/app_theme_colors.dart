import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'app_palette.dart';

/// 语义色层：组件只认角色，不认色值。
///
/// 角色命名不要带颜色词（`primary` 而不是 `blue`），
/// 暗色主题下同一个角色可以换一套色。
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> with Equatable {
  const AppThemeColors({
    required this.primary,
    required this.primaryHover,
    required this.primaryPressed,
    required this.primaryDisabled,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.textPrimary,
    required this.textRegular,
    required this.textSecondary,
    required this.textPlaceholder,
    required this.textInverse,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.divider,
    required this.disabledBackground,
    required this.disabledText,
    required this.overlay,
  });

  final Color primary;
  final Color primaryHover;
  final Color primaryPressed;
  final Color primaryDisabled;

  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  final Color textPrimary;
  final Color textRegular;
  final Color textSecondary;
  final Color textPlaceholder;
  final Color textInverse;

  final Color background;
  final Color surface;
  final Color surfaceMuted;

  final Color border;
  final Color divider;

  final Color disabledBackground;
  final Color disabledText;

  final Color overlay;

  static const light = AppThemeColors(
    // blue700 keeps white text at 5.45:1; blue500 only reaches 2.78:1.
    primary: AppPalette.blue700,
    primaryHover: AppPalette.blue600,
    primaryPressed: AppPalette.blue800,
    primaryDisabled: AppPalette.blue200,
    // 700 variants keep 12px status text above 4.5:1 on light surfaces.
    success: AppPalette.green700,
    warning: AppPalette.orange700,
    danger: AppPalette.red700,
    info: AppPalette.gray600,
    textPrimary: AppPalette.gray700,
    textRegular: AppPalette.gray600,
    textSecondary: AppPalette.gray600,
    textPlaceholder: AppPalette.gray600,
    textInverse: AppPalette.white,
    background: AppPalette.gray50,
    surface: AppPalette.white,
    surfaceMuted: AppPalette.gray100,
    border: AppPalette.gray300,
    divider: AppPalette.gray200,
    disabledBackground: AppPalette.gray100,
    disabledText: AppPalette.gray400,
    overlay: AppPalette.overlayLight,
  );

  static const dark = AppThemeColors(
    primary: AppPalette.blue400,
    primaryHover: AppPalette.blue300,
    primaryPressed: AppPalette.blue500,
    primaryDisabled: AppPalette.blue800,
    success: AppPalette.green500,
    warning: AppPalette.orange500,
    danger: AppPalette.red500,
    info: AppPalette.gray400,
    textPrimary: AppPalette.gray100,
    textRegular: AppPalette.gray300,
    textSecondary: AppPalette.gray400,
    textPlaceholder: AppPalette.gray500,
    textInverse: AppPalette.gray900,
    background: AppPalette.gray900,
    surface: AppPalette.gray800,
    surfaceMuted: AppPalette.gray850,
    border: AppPalette.gray600,
    divider: AppPalette.gray700,
    disabledBackground: AppPalette.gray850,
    disabledText: AppPalette.gray500,
    overlay: AppPalette.overlayDark,
  );

  @override
  List<Object?> get props => [
        primary,
        primaryHover,
        primaryPressed,
        primaryDisabled,
        success,
        warning,
        danger,
        info,
        textPrimary,
        textRegular,
        textSecondary,
        textPlaceholder,
        textInverse,
        background,
        surface,
        surfaceMuted,
        border,
        divider,
        disabledBackground,
        disabledText,
        overlay,
      ];

  @override
  AppThemeColors copyWith({
    Color? primary,
    Color? primaryHover,
    Color? primaryPressed,
    Color? primaryDisabled,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? textPrimary,
    Color? textRegular,
    Color? textSecondary,
    Color? textPlaceholder,
    Color? textInverse,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? divider,
    Color? disabledBackground,
    Color? disabledText,
    Color? overlay,
  }) {
    return AppThemeColors(
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      primaryDisabled: primaryDisabled ?? this.primaryDisabled,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      textPrimary: textPrimary ?? this.textPrimary,
      textRegular: textRegular ?? this.textRegular,
      textSecondary: textSecondary ?? this.textSecondary,
      textPlaceholder: textPlaceholder ?? this.textPlaceholder,
      textInverse: textInverse ?? this.textInverse,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      disabledBackground: disabledBackground ?? this.disabledBackground,
      disabledText: disabledText ?? this.disabledText,
      overlay: overlay ?? this.overlay,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primaryDisabled: Color.lerp(primaryDisabled, other.primaryDisabled, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textRegular: Color.lerp(textRegular, other.textRegular, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textPlaceholder: Color.lerp(textPlaceholder, other.textPlaceholder, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      disabledBackground:
          Color.lerp(disabledBackground, other.disabledBackground, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppThemeColors get appColors =>
      Theme.of(this).extension<AppThemeColors>() ?? AppThemeColors.light;
}

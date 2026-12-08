import 'package:flutter/painting.dart';

/// 全项目唯一允许出现 `Color(0x...)` / `Colors.*` 的地方。
///
/// 命名规则：色相 + 明度档位（50 最浅，900 最深）。
/// 新增颜色时加一个 swatch，不要在组件里写色值。
abstract final class AppPalette {
  // Brand blue（Element UI primary scale）
  static const blue50 = Color(0xFFECF5FF);
  static const blue100 = Color(0xFFD9ECFF);
  static const blue200 = Color(0xFFC6E2FF);
  static const blue300 = Color(0xFFA0CFFF);
  static const blue400 = Color(0xFF79BBFF);
  static const blue500 = Color(0xFF409EFF);
  static const blue600 = Color(0xFF337ECC);
  static const blue700 = Color(0xFF2A6BB3);
  static const blue800 = Color(0xFF1F4F85);
  static const blue900 = Color(0xFF163A63);

  // Success
  static const green50 = Color(0xFFF0F9EB);
  static const green500 = Color(0xFF67C23A);
  static const green600 = Color(0xFF529B2E);
  static const green700 = Color(0xFF3E7A22);

  // Warning
  static const orange50 = Color(0xFFFDF6EC);
  static const orange500 = Color(0xFFE6A23C);
  static const orange600 = Color(0xFFB88230);
  static const orange700 = Color(0xFF8A6124);

  // Danger
  static const red50 = Color(0xFFFEF0F0);
  static const red500 = Color(0xFFF56C6C);
  static const red600 = Color(0xFFC45656);
  static const red700 = Color(0xFF933F3F);

  // Neutral
  static const gray50 = Color(0xFFF5F7FA);
  static const gray100 = Color(0xFFF0F2F5);
  static const gray200 = Color(0xFFE4E7ED);
  static const gray300 = Color(0xFFDCDFE6);
  static const gray400 = Color(0xFFC0C4CC);
  static const gray500 = Color(0xFF909399);
  static const gray600 = Color(0xFF606266);
  static const gray700 = Color(0xFF303133);
  static const gray800 = Color(0xFF1F2229);
  static const gray850 = Color(0xFF262A33);
  static const gray900 = Color(0xFF14161A);

  // Base
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Color(0x00000000);
  static const overlayLight = Color(0x66000000);
  static const overlayDark = Color(0x99000000);

  // Watermark / camera overlay
  static const watermarkScrim = Color(0x8C000000);
  static const cameraHint = Color(0xB3FFFFFF);
  static const cameraOutline = Color(0x8AFFFFFF);
}

/// 尺寸 / 圆角 / 动效 token。
///
/// 组件里不要写 `height: 56` 这类字面量，统一引用这里。
abstract final class Insets {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class Breakpoints {
  static const compact = 600.0;
  static const expanded = 840.0;
  static const large = 1200.0;
}

abstract final class Radii {
  static const sm = 4.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const pill = 999.0;
}

abstract final class ControlSize {
  static const appBar = 56.0;
  static const navBar = 80.0;
  static const button = 52.0;
  static const input = 56.0;
  static const icon = 24.0;
  static const iconLarge = 32.0;
  static const logo = 64.0;
  static const touchTarget = 48.0;
}

abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 320);
}

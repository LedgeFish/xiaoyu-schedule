import 'package:material_ui/material_ui.dart';

/// 语义化颜色令牌。组件里禁止写死色值，一律从这里取。
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.card,
    required this.tint,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.brand,
    required this.brandPressed,
    required this.brandSoft,
    required this.border,
    required this.warn,
    required this.success,
  });

  final Color canvas;
  final Color card;
  final Color tint;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color brand;
  final Color brandPressed;
  final Color brandSoft;
  final Color border;
  final Color warn;
  final Color success;

  static const light = AppColors(
    canvas: Color(0xFFF6F9FE),
    card: Color(0xFFFFFFFF),
    tint: Color(0xFFEEF4FF),
    textPrimary: Color(0xFF16233A),
    textSecondary: Color(0xFF5A6B85),
    textTertiary: Color(0xFF8C9AB0),
    brand: Color(0xFF2F6BFF),
    brandPressed: Color(0xFF4C82FF),
    brandSoft: Color(0xFFE3EDFF),
    border: Color(0xFFE6EDF7),
    warn: Color(0xFFF2994A),
    success: Color(0xFF34B37E),
  );

  static const dark = AppColors(
    canvas: Color(0xFF0E1626),
    card: Color(0xFF162033),
    tint: Color(0xFF1C2A44),
    textPrimary: Color(0xFFE8EEF9),
    textSecondary: Color(0xFF9AACC7),
    textTertiary: Color(0xFF6B7C99),
    brand: Color(0xFF6E9BFF),
    brandPressed: Color(0xFF8AB0FF),
    brandSoft: Color(0xFF22304A),
    border: Color(0xFF22304A),
    warn: Color(0xFFFFB169),
    success: Color(0xFF4FD1A5),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? card,
    Color? tint,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? brand,
    Color? brandPressed,
    Color? brandSoft,
    Color? border,
    Color? warn,
    Color? success,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      tint: tint ?? this.tint,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      brand: brand ?? this.brand,
      brandPressed: brandPressed ?? this.brandPressed,
      brandSoft: brandSoft ?? this.brandSoft,
      border: border ?? this.border,
      warn: warn ?? this.warn,
      success: success ?? this.success,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      tint: Color.lerp(tint, other.tint, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandPressed: Color.lerp(brandPressed, other.brandPressed, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      border: Color.lerp(border, other.border, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      success: Color.lerp(success, other.success, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

/// 便签纸色。同一页里的便签略有差异，像真的贴在墙上。
abstract final class NotePaper {
  static const List<Color> _light = <Color>[
    Color(0xFFFFFFFF),
    Color(0xFFF4F8FF),
    Color(0xFFEFF7FF),
    Color(0xFFFFFCF4),
  ];

  static const List<Color> _dark = <Color>[
    Color(0xFF162033),
    Color(0xFF17243A),
    Color(0xFF162A33),
    Color(0xFF1D2436),
  ];

  static Color of(String seed, Brightness brightness) {
    final list = brightness == Brightness.dark ? _dark : _light;
    return list[seed.hashCode.abs() % list.length];
  }
}

/// 间距刻度（4 的倍数）。
abstract final class Insets {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
}

/// 圆角。
abstract final class Radii {
  static const double card = 16;
  static const double sheet = 20;
  static const double pill = 999;
}

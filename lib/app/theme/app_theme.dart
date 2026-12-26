import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildTheme(AppColors c, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.brand,
      brightness: brightness,
    ).copyWith(surface: c.canvas, primary: c.brand),
  );

  final textTheme = base.textTheme.copyWith(
    titleMedium: TextStyle(
      fontSize: 17,
      height: 24 / 17,
      fontWeight: FontWeight.w600,
      color: c.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      height: 22 / 15,
      color: c.textPrimary,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      color: c.textSecondary,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 14 / 11,
      color: c.textTertiary,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.canvas,
    canvasColor: c.canvas,
    textTheme: textTheme,
    dividerColor: c.border,
    extensions: <ThemeExtension<dynamic>>[c],
    splashColor: c.brandSoft.withValues(alpha: 0.5),
    highlightColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? c.tint : c.textPrimary,
      contentTextStyle: TextStyle(color: isDark ? c.textPrimary : Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

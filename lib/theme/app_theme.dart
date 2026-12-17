import "package:flutter/material.dart";

/// ألوان دافية مناسبة لتطبيق أكل.
class AppTheme {
  static const Color seed = Color(0xFFC75B26);

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFFFF8F0),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// أيقونة مناسبة لكل تصنيف وصفات.
IconData categoryIcon(String category) {
  switch (category) {
    case "فطار":
      return Icons.free_breakfast;
    case "غدا":
      return Icons.lunch_dining;
    case "عشا":
      return Icons.dinner_dining;
    case "حلويات":
      return Icons.cake;
    default:
      return Icons.restaurant;
  }
}

import "package:flutter/material.dart";

import "../models/recipe.dart";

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
      return Icons.egg_alt;
    case "غدا":
      return Icons.rice_bowl;
    case "عشا":
      return Icons.dinner_dining;
    case "حلويات":
      return Icons.cake;
    default:
      return Icons.restaurant;
  }
}

/// أيقونة مناسبة لكل وصفة بعينها، وبنرجع لأيقونة التصنيف لو الوصفة
/// مش معروفة (مثلًا وصفة جديدة لسه ما اتضافتش هنا).
IconData recipeIcon(Recipe recipe) {
  switch (recipe.id) {
    case "ful-medames":
      return Icons.soup_kitchen;
    case "shakshuka":
      return Icons.egg_alt;
    case "oatmeal-dates":
      return Icons.breakfast_dining;
    case "koshari":
      return Icons.rice_bowl;
    case "molokhia-chicken":
      return Icons.soup_kitchen;
    case "mahshi":
      return Icons.dinner_dining;
    case "grilled-fish":
      return Icons.set_meal;
    case "pasta-bechamel":
      return Icons.ramen_dining;
    case "lentil-soup":
      return Icons.soup_kitchen;
    case "feteer":
      return Icons.bakery_dining;
    case "tuna-salad":
      return Icons.eco;
    case "hawawshi":
      return Icons.bakery_dining;
    case "umm-ali":
      return Icons.bakery_dining;
    case "rice-pudding":
      return Icons.rice_bowl;
    case "basbousa":
      return Icons.cake;
    default:
      return categoryIcon(recipe.category);
  }
}

import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

import "../models/recipe.dart";

/// ألوان دافية مناسبة لتطبيق أكل، وخط Cairo في التطبيق كله.
/// الخط بيتحمّل وقت التشغيل وبيتخزن بعد أول مرة؛ لو النت مش متاح
/// النص بيظهر بالخط الافتراضي عادي من غير ما التطبيق يقع.
class AppTheme {
  static const Color seed = Color(0xFFC75B26);

  static TextTheme _cairoTextTheme(TextTheme base) {
    final TextTheme cairo = GoogleFonts.cairoTextTheme(base);
    return cairo.copyWith(
      displayLarge: cairo.displayLarge?.copyWith(fontWeight: FontWeight.bold),
      displayMedium: cairo.displayMedium?.copyWith(fontWeight: FontWeight.bold),
      displaySmall: cairo.displaySmall?.copyWith(fontWeight: FontWeight.bold),
      headlineLarge: cairo.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
      headlineMedium:
          cairo.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
      headlineSmall: cairo.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      titleLarge: cairo.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      titleMedium: cairo.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: cairo.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: cairo.bodyLarge?.copyWith(fontWeight: FontWeight.normal),
      bodyMedium: cairo.bodyMedium?.copyWith(fontWeight: FontWeight.normal),
      bodySmall: cairo.bodySmall?.copyWith(fontWeight: FontWeight.normal),
      labelLarge:
          cairo.labelLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.65),
      labelMedium: cairo.labelMedium
          ?.copyWith(fontWeight: FontWeight.w500, height: 1.65),
      labelSmall:
          cairo.labelSmall?.copyWith(fontWeight: FontWeight.w500, height: 1.65),
    );
  }

  static ThemeData _theme(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor:
          brightness == Brightness.light ? const Color(0xFFFFF8F0) : null,
    );
    final TextTheme textTheme = _cairoTextTheme(base.textTheme);
    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: _cairoTextTheme(base.primaryTextTheme),
      appBarTheme: AppBarTheme(
        backgroundColor:
            brightness == Brightness.light ? scheme.primary : scheme.surface,
        foregroundColor: brightness == Brightness.light
            ? scheme.onPrimary
            : scheme.onSurface,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: brightness == Brightness.light
              ? scheme.onPrimary
              : scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      // خط Cairo أطول من الخط الافتراضي، فالشيبس محتاجة ارتفاع سطر
      // وحشو رأسي كفاية عشان الحروف العربية ما تتقصش من فوق أو تحت.
      chipTheme: base.chipTheme.copyWith(
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  static ThemeData light() => _theme(Brightness.light);

  static ThemeData dark() => _theme(Brightness.dark);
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
    case "taamia":
      return Icons.lunch_dining;
    case "eggs-basturma":
      return Icons.egg_alt;
    case "cottage-cheese-salad":
      return Icons.eco;
    case "vegetable-omelette":
      return Icons.breakfast_dining;
    case "bamia-meat":
      return Icons.soup_kitchen;
    case "fatta-meat":
      return Icons.rice_bowl;
    case "yogurt-grilled-chicken":
      return Icons.dinner_dining;
    case "moussaka":
      return Icons.dinner_dining;
    case "singari-fish":
      return Icons.set_meal;
    case "vegetable-soup":
      return Icons.soup_kitchen;
    case "alexandrian-liver":
      return Icons.lunch_dining;
    case "toasted-pasta":
      return Icons.ramen_dining;
    case "kunafa-nuts":
      return Icons.bakery_dining;
    case "qamar-eldin-pudding":
      return Icons.cake;
    case "balah-el-sham":
      return Icons.bakery_dining;
    default:
      return categoryIcon(recipe.category);
  }
}

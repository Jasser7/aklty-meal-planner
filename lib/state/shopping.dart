import "../models/recipe.dart";

/// عنصر واحد في قائمة المشتريات: مكوّن مجمّع من كل وصفات الخطة.
class ShoppingItem {
  const ShoppingItem({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.times,
  });

  /// اسم المكون زي ما ظهر أول مرة في الخطة، زي «طماطم».
  final String name;

  /// وحدة القياس، زي «حبة» أو «كيلو».
  final String unit;

  /// مجموع الكميات المطلوبة من كل الوصفات.
  final double quantity;

  /// عدد الوصفات في خطة الأسبوع اللي محتاجة المكون ده بنفس الوحدة.
  final int times;

  /// مفتاح التجميع والمقارنة: الاسم بعد التظبيط مع الوحدة،
  /// بنفس صيغة مفتاح المكون في الوصفة.
  String get key => "${normalizeArabic(name)}|$unit";

  /// نص العرض، زي «طماطم — 3 حبة».
  /// لو الكمية صفر أو أقل بيظهر الاسم بس.
  String get label {
    if (quantity <= 0) {
      return name;
    }
    final String unitSuffix = unit.trim().isEmpty ? "" : " ${unit.trim()}";
    return "$name — ${formatQuantity(quantity)}$unitSuffix";
  }
}

/// حالة مؤقتة أثناء التجميع قبل ما تتحول لعنصر مشتريات نهائي.
class _ShoppingAccumulator {
  _ShoppingAccumulator(this.name, this.unit);

  final String name;
  final String unit;
  double quantity = 0;
  int times = 0;
}

/// بيجمّع مكونات وصفات الخطة في قائمة مشتريات واحدة مرتبة أبجديًا بالاسم
/// وبعدين بالوحدة. التجميع بيكون بالاسم بعد التظبيط مع الوحدة، فالمكون نفسه
/// بوحدات مختلفة يفضل عناصر منفصلة، والكميات بتتجمع وعدد الوصفات بيتحسب.
List<ShoppingItem> aggregateShoppingList(Iterable<Recipe> plannedRecipes) {
  final Map<String, _ShoppingAccumulator> byKey =
      <String, _ShoppingAccumulator>{};

  for (final Recipe recipe in plannedRecipes) {
    final Set<String> keysInRecipe = <String>{};
    for (final Ingredient ingredient in recipe.ingredients) {
      final _ShoppingAccumulator accumulator = byKey.putIfAbsent(
        ingredient.key,
        () => _ShoppingAccumulator(ingredient.name, ingredient.unit),
      );
      accumulator.quantity += ingredient.quantity;
      // الوصفة الواحدة تتحسب مرة واحدة حتى لو المكون متكرر فيها.
      if (keysInRecipe.add(ingredient.key)) {
        accumulator.times += 1;
      }
    }
  }

  final List<ShoppingItem> items = byKey.values
      .map(
        (_ShoppingAccumulator accumulator) => ShoppingItem(
          name: accumulator.name,
          unit: accumulator.unit,
          quantity: accumulator.quantity,
          times: accumulator.times,
        ),
      )
      .toList()
    ..sort((ShoppingItem a, ShoppingItem b) {
      final int byName = a.name.compareTo(b.name);
      if (byName != 0) return byName;
      return a.unit.compareTo(b.unit);
    });
  return items;
}

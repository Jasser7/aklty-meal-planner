import "../models/recipe.dart";

/// عنصر واحد في قائمة المشتريات.
class ShoppingItem {
  const ShoppingItem({required this.name, required this.times});

  final String name;

  /// عدد الوصفات في خطة الأسبوع اللي محتاجة المكون ده.
  final int times;
}

/// بيجمّع مكونات وصفات الخطة في قائمة مشتريات واحدة مرتبة أبجديًا،
/// وبيعدّ كل مكون ظهر في كام وصفة.
List<ShoppingItem> aggregateShoppingList(Iterable<Recipe> plannedRecipes) {
  final Map<String, int> counts = <String, int>{};
  for (final Recipe recipe in plannedRecipes) {
    for (final String ingredient in recipe.ingredients) {
      counts[ingredient] = (counts[ingredient] ?? 0) + 1;
    }
  }
  final List<String> names = counts.keys.toList()..sort();
  return names
      .map((String name) => ShoppingItem(name: name, times: counts[name]!))
      .toList();
}

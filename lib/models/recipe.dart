/// تصنيفات الوصفات في التطبيق.
class RecipeCategory {
  static const String breakfast = "فطار";
  static const String lunch = "غدا";
  static const String dinner = "عشا";
  static const String dessert = "حلويات";

  static const List<String> all = <String>[breakfast, lunch, dinner, dessert];
}

/// وصفة واحدة بكل بياناتها.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.calories,
    required this.difficulty,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.colorValue,
  });

  final String id;
  final String title;
  final String category;

  /// وقت التحضير والطبخ بالدقائق.
  final int minutes;

  /// سعرات تقريبية للحصة الواحدة.
  final int calories;

  /// سهلة / متوسطة / محتاجة صبر
  final String difficulty;

  final int servings;
  final List<String> ingredients;
  final List<String> steps;

  /// لون ترويسة البطاقة (ARGB) حتى لا نعتمد على صور خارجية.
  final int colorValue;

  bool matchesQuery(String query) {
    final String q = query.trim();
    if (q.isEmpty) return true;
    if (title.contains(q)) return true;
    return ingredients.any((String ingredient) => ingredient.contains(q));
  }
}

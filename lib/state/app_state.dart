import "dart:convert";

import "package:flutter/foundation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../data/recipes_data.dart";
import "../models/recipe.dart";
import "shopping.dart";

/// وجبات اليوم في الخطة الأسبوعية.
class MealSlot {
  static const String breakfast = "breakfast";
  static const String lunch = "lunch";
  static const String dinner = "dinner";

  static const List<String> all = <String>[breakfast, lunch, dinner];

  static String label(String slot) {
    switch (slot) {
      case breakfast:
        return "فطار";
      case lunch:
        return "غدا";
      case dinner:
        return "عشا";
      default:
        return slot;
    }
  }

  /// التصنيف المناسب لكل وجبة عند الاختيار من الوصفات.
  static String categoryFor(String slot) {
    switch (slot) {
      case breakfast:
        return RecipeCategory.breakfast;
      case lunch:
        return RecipeCategory.lunch;
      case dinner:
        return RecipeCategory.dinner;
      default:
        return RecipeCategory.lunch;
    }
  }
}

const List<String> kWeekDays = <String>[
  "السبت",
  "الأحد",
  "الاثنين",
  "الثلاثاء",
  "الأربعاء",
  "الخميس",
  "الجمعة",
];

/// مؤشر النهاردة في [kWeekDays] اللي بيبدأ بالسبت:
/// السبت 0، الأحد 1، ... الجمعة 6.
/// [DateTime.weekday] بيبدأ بالاثنين (1) لحد الأحد (7).
int todayPlanIndex([DateTime? now]) {
  final int weekday = (now ?? DateTime.now()).weekday;
  return (weekday + 1) % 7;
}

/// حالة التطبيق كلها، وبتتحفظ محليًا بـ shared_preferences.
class AppState extends ChangeNotifier {
  AppState() {
    _load();
  }

  static const String _favoritesKey = "favorites";
  static const String _planKey = "weekly_plan";
  static const String _checkedKey = "checked_shopping";
  static const String _darkKey = "dark_mode";
  static const String _introSeenKey = "intro_seen";

  bool _loaded = false;
  bool get loaded => _loaded;

  final Set<String> _favorites = <String>{};
  Set<String> get favorites => Set<String>.unmodifiable(_favorites);

  /// مفتاح الخانة: "dayIndex-slot" والقيمة: id الوصفة.
  final Map<String, String> _plan = <String, String>{};
  Map<String, String> get plan => Map<String, String>.unmodifiable(_plan);

  final Set<String> _checkedShopping = <String>{};
  Set<String> get checkedShopping => Set<String>.unmodifiable(_checkedShopping);

  bool _darkMode = false;
  bool get darkMode => _darkMode;

  /// هل المستخدم شاف شاشة المثال التوضيحي قبل كده؟
  bool _introSeen = false;
  bool get introSeen => _introSeen;

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _favorites.addAll(prefs.getStringList(_favoritesKey) ?? <String>[]);
    _checkedShopping.addAll(prefs.getStringList(_checkedKey) ?? <String>[]);
    _darkMode = prefs.getBool(_darkKey) ?? false;
    _introSeen = prefs.getBool(_introSeenKey) ?? false;
    final String? planJson = prefs.getString(_planKey);
    if (planJson != null && planJson.isNotEmpty) {
      final Object? decoded = jsonDecode(planJson);
      if (decoded is Map<String, dynamic>) {
        decoded.forEach((String key, dynamic value) {
          if (value is String) _plan[key] = value;
        });
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favorites.toList());
    await prefs.setStringList(_checkedKey, _checkedShopping.toList());
    await prefs.setBool(_darkKey, _darkMode);
    await prefs.setBool(_introSeenKey, _introSeen);
    await prefs.setString(_planKey, jsonEncode(_plan));
  }

  bool isFavorite(String recipeId) => _favorites.contains(recipeId);

  void toggleFavorite(String recipeId) {
    if (!_favorites.remove(recipeId)) {
      _favorites.add(recipeId);
    }
    notifyListeners();
    _save();
  }

  List<Recipe> get favoriteRecipes => kRecipes
      .where((Recipe recipe) => _favorites.contains(recipe.id))
      .toList();

  static String slotKey(int dayIndex, String slot) => "$dayIndex-$slot";

  Recipe? plannedRecipe(int dayIndex, String slot) {
    final String? id = _plan[slotKey(dayIndex, slot)];
    if (id == null) return null;
    return recipeById(id);
  }

  void setPlannedRecipe(int dayIndex, String slot, String? recipeId) {
    final String key = slotKey(dayIndex, slot);
    if (recipeId == null) {
      _plan.remove(key);
    } else {
      _plan[key] = recipeId;
    }
    notifyListeners();
    _save();
  }

  /// بيملا خانات الأسبوع الفاضية بس، من غير ما يغيّر أي اختيار موجود.
  ///
  /// لكل خانة بيختار من وصفات تصنيفها (فطار/غدا/عشا) الأقل استخدامًا
  /// في الخطة كلها لحد دلوقتي، فالتكرارات بتتوزع على قد ما تقدر،
  /// وبيتجنب نفس الوصفة مرتين في نفس اليوم لو فيه بديل.
  /// كسر التعادل حتمي وبيتلف على حسب اليوم عشان الأيام تختلف.
  void fillWeek() {
    final Map<String, int> usage = <String, int>{};
    for (final String id in _plan.values) {
      usage[id] = (usage[id] ?? 0) + 1;
    }

    bool changed = false;
    for (int dayIndex = 0; dayIndex < kWeekDays.length; dayIndex++) {
      for (final String slot in MealSlot.all) {
        final String key = slotKey(dayIndex, slot);
        if (_plan.containsKey(key)) continue;

        final String category = MealSlot.categoryFor(slot);
        List<Recipe> candidates = kRecipes
            .where((Recipe recipe) => recipe.category == category)
            .toList();
        if (candidates.isEmpty) candidates = List<Recipe>.of(kRecipes);
        if (candidates.isEmpty) continue;

        // تجنّب نفس الوصفة مرتين في نفس اليوم لو فيه بديل.
        final Set<String> usedToday = <String>{
          for (final String otherSlot in MealSlot.all)
            if (_plan[slotKey(dayIndex, otherSlot)] != null)
              _plan[slotKey(dayIndex, otherSlot)]!,
        };
        final List<Recipe> notUsedToday = candidates
            .where((Recipe recipe) => !usedToday.contains(recipe.id))
            .toList();
        if (notUsedToday.isNotEmpty) candidates = notUsedToday;

        // الأقل استخدامًا يكسب؛ والتعادل بيتحسم بترتيب ملفوف على
        // حسب اليوم، فكل يوم بيبدأ من وصفة مختلفة.
        Recipe? best;
        int bestUsage = 0;
        int bestRank = 0;
        for (int i = 0; i < candidates.length; i++) {
          final Recipe recipe = candidates[i];
          final int used = usage[recipe.id] ?? 0;
          final int rank = (i - dayIndex) % candidates.length;
          if (best == null ||
              used < bestUsage ||
              (used == bestUsage && rank < bestRank)) {
            best = recipe;
            bestUsage = used;
            bestRank = rank;
          }
        }

        _plan[key] = best!.id;
        usage[best.id] = bestUsage + 1;
        changed = true;
      }
    }

    if (!changed) return;
    notifyListeners();
    _save();
  }

  void clearPlan() {
    _plan.clear();
    _checkedShopping.clear();
    notifyListeners();
    _save();
  }

  int get plannedMealsCount => _plan.length;

  List<ShoppingItem> get shoppingList {
    final List<Recipe> planned = <Recipe>[];
    for (final String id in _plan.values) {
      final Recipe? recipe = recipeById(id);
      if (recipe != null) planned.add(recipe);
    }
    return aggregateShoppingList(planned);
  }

  bool isShoppingChecked(String ingredient) =>
      _checkedShopping.contains(ingredient);

  void toggleShoppingChecked(String ingredient) {
    if (!_checkedShopping.remove(ingredient)) {
      _checkedShopping.add(ingredient);
    }
    notifyListeners();
    _save();
  }

  /// تعليم شاشة المثال كمُشاهدة؛ أمثلة العرض نفسها مش بتتحفظ أبدًا،
  /// والخطة والمفضلة والمشتريات بيبدأوا فاضيين.
  void markIntroSeen() {
    _introSeen = true;
    notifyListeners();
    _save();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
    _save();
  }
}

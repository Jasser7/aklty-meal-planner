import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/state/app_state.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

Future<AppState> freshState() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final AppState state = AppState();
  while (!state.loaded) {
    await Future<void>.delayed(Duration.zero);
  }
  return state;
}

void main() {
  group("todayPlanIndex", () {
    test("السبت أول الأسبوع والأحد تانيه والجمعة آخره", () {
      // 2026-12-19 سبت، 2026-12-20 أحد، 2026-12-18 جمعة.
      expect(todayPlanIndex(DateTime(2026, 12, 19)), 0);
      expect(todayPlanIndex(DateTime(2026, 12, 20)), 1);
      expect(todayPlanIndex(DateTime(2026, 12, 21)), 2);
      expect(todayPlanIndex(DateTime(2026, 12, 18)), 6);
      expect(kWeekDays[todayPlanIndex(DateTime(2026, 12, 19))], "السبت");
      expect(kWeekDays[todayPlanIndex(DateTime(2026, 12, 18))], "الجمعة");
    });
  });

  group("fillWeek", () {
    test("بيملا الـ21 خانة كلهم من خطة فاضية وبتصنيف كل وجبة", () async {
      final AppState state = await freshState();
      expect(state.plannedMealsCount, 0);

      state.fillWeek();

      expect(state.plannedMealsCount, 21);
      for (int dayIndex = 0; dayIndex < kWeekDays.length; dayIndex++) {
        for (final String slot in MealSlot.all) {
          final Recipe? recipe = state.plannedRecipe(dayIndex, slot);
          expect(recipe, isNotNull, reason: "$dayIndex-$slot فاضية");
          expect(recipe!.category, MealSlot.categoryFor(slot));
        }
      }
    });

    test("مش بيغيّر الاختيارات الموجودة وبيكمل الفاضي بس", () async {
      final AppState state = await freshState();
      state.setPlannedRecipe(0, MealSlot.lunch, "koshari");
      // اختيار غير معتاد للعشا: برضه لازم يفضل زي ما هو.
      state.setPlannedRecipe(2, MealSlot.dinner, "basbousa");

      state.fillWeek();

      expect(state.plannedMealsCount, 21);
      expect(state.plannedRecipe(0, MealSlot.lunch)?.id, "koshari");
      expect(state.plannedRecipe(2, MealSlot.dinner)?.id, "basbousa");
    });

    test("بيوزّع التكرارات ومش بيكرر وصفة مرتين في نفس اليوم", () async {
      final AppState state = await freshState();
      state.fillWeek();

      final Map<String, int> usage = <String, int>{};
      for (final String id in state.plan.values) {
        usage[id] = (usage[id] ?? 0) + 1;
      }

      // الفطار 3 وصفات على 7 خانات: أكتر وصفة تتكرر 3 مرات.
      final Iterable<Recipe> breakfasts = kRecipes.where(
        (Recipe recipe) => recipe.category == RecipeCategory.breakfast,
      );
      for (final Recipe recipe in breakfasts) {
        expect(usage[recipe.id] ?? 0, lessThanOrEqualTo(3),
            reason: "${recipe.id} اتكررت كتير في الفطار");
      }
      // وعمومًا مفيش وصفة بتتكرر أكتر من 3 مرات في الأسبوع كله.
      for (final MapEntry<String, int> entry in usage.entries) {
        expect(entry.value, lessThanOrEqualTo(3),
            reason: "${entry.key} اتكررت ${entry.value} مرات");
      }

      for (int dayIndex = 0; dayIndex < kWeekDays.length; dayIndex++) {
        final Set<String> dayIds = <String>{
          for (final String slot in MealSlot.all)
            state.plan[AppState.slotKey(dayIndex, slot)]!,
        };
        expect(dayIds.length, MealSlot.all.length,
            reason: "يوم $dayIndex فيه وصفة متكررة");
      }
    });

    test("خطة كاملة: fillWeek تاني مش بيغيّر حاجة", () async {
      final AppState state = await freshState();
      state.fillWeek();
      final Map<String, String> before = Map<String, String>.of(state.plan);

      state.fillWeek();

      expect(state.plan, before);
    });
  });
}

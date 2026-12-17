import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/state/shopping.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("بيانات الوصفات", () {
    test("فيه 12 وصفة على الأقل وكلها كاملة البيانات", () {
      expect(kRecipes.length, greaterThanOrEqualTo(12));
      for (final Recipe recipe in kRecipes) {
        expect(recipe.title, isNotEmpty);
        expect(RecipeCategory.all, contains(recipe.category));
        expect(recipe.minutes, greaterThan(0));
        expect(recipe.calories, greaterThan(0));
        expect(recipe.ingredients, isNotEmpty);
        expect(recipe.steps, isNotEmpty);
      }
    });

    test("معرّفات الوصفات فريدة", () {
      final Set<String> ids =
          kRecipes.map((Recipe recipe) => recipe.id).toSet();
      expect(ids.length, kRecipes.length);
    });

    test("البحث بيشتغل بالاسم وبالمكونات", () {
      final Recipe koshari = recipeById("koshari")!;
      expect(koshari.matchesQuery("كشري"), isTrue);
      expect(koshari.matchesQuery("عدس"), isTrue);
      expect(koshari.matchesQuery("سمك"), isFalse);
      expect(koshari.matchesQuery(""), isTrue);
    });
  });

  group("قائمة المشتريات", () {
    test("بتجمّع المكونات المتكررة وبتعدّها", () {
      final Recipe ful = recipeById("ful-medames")!;
      final Recipe shakshuka = recipeById("shakshuka")!;
      final List<ShoppingItem> items = aggregateShoppingList(<Recipe>[
        ful,
        shakshuka,
        ful,
      ]);

      final ShoppingItem fulItem = items.firstWhere(
        (ShoppingItem item) => item.name == "علبة فول مدمس",
      );
      expect(fulItem.times, 2);

      final ShoppingItem eggs = items.firstWhere(
        (ShoppingItem item) => item.name == "4 بيضات",
      );
      expect(eggs.times, 1);
    });

    test("خطة فاضية يعني قائمة فاضية", () {
      expect(aggregateShoppingList(const <Recipe>[]), isEmpty);
    });
  });
}

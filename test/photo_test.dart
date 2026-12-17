import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/theme/app_theme.dart";
import "package:aklty_meal_planner/widgets/recipe_card.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  const Set<String> noPhotoRecipeIds = <String>{
    "eggs-basturma",
    "qamar-eldin-pudding",
    "balah-el-sham",
  };

  test("كل وصفة ليها صورة Pexels صحيحة أو من الوصفات المعروفة بلا صورة", () {
    expect(kRecipes, hasLength(30));

    for (final Recipe recipe in kRecipes) {
      if (noPhotoRecipeIds.contains(recipe.id)) {
        expect(recipe.imageUrl, isNull, reason: recipe.title);
        expect(recipe.thumbnailImageUrl, isNull, reason: recipe.title);
        continue;
      }

      final Uri? uri = Uri.tryParse(recipe.imageUrl ?? "");
      expect(uri, isNotNull, reason: recipe.title);
      expect(uri!.scheme, "https", reason: recipe.title);
      expect(uri.host, "images.pexels.com", reason: recipe.title);
      expect(uri.queryParameters["w"], "800", reason: recipe.title);
      expect(
        Uri.parse(recipe.thumbnailImageUrl!).queryParameters["w"],
        "400",
        reason: recipe.title,
      );
    }

    expect(
      kRecipes.where((Recipe recipe) => recipe.imageUrl != null),
      hasLength(27),
    );
  });

  for (final String recipeId in <String>["shakshuka", "balah-el-sham"]) {
    testWidgets("بطاقة $recipeId بتتعرض من غير فيضان على عرض ضيق",
        (WidgetTester tester) async {
      final Recipe recipe = recipeById(recipeId)!;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 146,
                  height: 228,
                  child: RecipeCard(
                    recipe: recipe,
                    isFavorite: false,
                    onTap: () {},
                    onFavoriteTap: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(recipe.title), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

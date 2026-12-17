import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/screens/recipe_detail_screen.dart";
import "package:aklty_meal_planner/state/app_state.dart";
import "package:aklty_meal_planner/theme/app_theme.dart";
import "package:aklty_meal_planner/widgets/recipe_card.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  testWidgets("بطاقة الوصفة بتعرض أول لمحتين من غير فيضان",
      (WidgetTester tester) async {
    final Recipe recipe = recipeById("shakshuka")!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 158,
                height: 226,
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

    expect(find.text(RecipeTag.quick), findsOneWidget);
    expect(find.text(RecipeTag.light), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("تفاصيل الوصفة بتعرض سر الطعم واللمحات",
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final Recipe recipe = recipeById("kunafa-nuts")!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: RecipeDetailScreen(recipe: recipe, state: AppState()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text("سر الطعم"), findsOneWidget);
    expect(find.text(recipe.secretTip), findsOneWidget);
    expect(find.text(RecipeTag.ramadanDesserts), findsOneWidget);
    expect(find.text(RecipeTag.gathering), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

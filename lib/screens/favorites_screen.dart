import "package:flutter/material.dart";

import "../models/recipe.dart";
import "../state/app_state.dart";
import "../widgets/recipe_card.dart";
import "recipe_detail_screen.dart";

/// الوصفات المفضلة.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.state,
    required this.onBrowseRecipes,
  });

  final AppState state;

  /// بيتنادى لما المستخدم يدوس «تصفح الوصفات» في الحالة الفاضية،
  /// عشان الهيكل الرئيسي يبدّل لتبويب الوصفات.
  final VoidCallback onBrowseRecipes;

  @override
  Widget build(BuildContext context) {
    final List<Recipe> favorites = state.favoriteRecipes;
    if (favorites.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.favorite_border, size: 64),
              const SizedBox(height: 16),
              const Text(
                "لسه مفيش وصفات مفضلة.\n"
                "دوس على القلب في أي وصفة عشان تلاقيها هنا.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onBrowseRecipes,
                child: const Text("تصفح الوصفات"),
              ),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: favorites.length,
      itemBuilder: (BuildContext context, int index) {
        final Recipe recipe = favorites[index];
        return RecipeCard(
          recipe: recipe,
          isFavorite: true,
          onFavoriteTap: () => state.toggleFavorite(recipe.id),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    RecipeDetailScreen(recipe: recipe, state: state),
              ),
            );
          },
        );
      },
    );
  }
}

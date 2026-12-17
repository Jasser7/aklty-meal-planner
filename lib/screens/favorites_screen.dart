import "package:flutter/material.dart";

import "../models/recipe.dart";
import "../state/app_state.dart";
import "../widgets/recipe_card.dart";
import "recipe_detail_screen.dart";

/// الوصفات المفضلة.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<Recipe> favorites = state.favoriteRecipes;
    if (favorites.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.favorite_border, size: 64),
              SizedBox(height: 16),
              Text(
                "لسه مفيش وصفات مفضلة.\n"
                "دوس على القلب في أي وصفة عشان تلاقيها هنا.",
                textAlign: TextAlign.center,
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

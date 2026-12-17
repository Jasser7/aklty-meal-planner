import "package:flutter/material.dart";

import "../data/recipes_data.dart";
import "../models/recipe.dart";
import "../state/app_state.dart";
import "../widgets/recipe_grid.dart";
import "recipe_detail_screen.dart";

/// شاشة الوصفات مع بحث بالاسم أو المكونات وفلترة بالتصنيف.
class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  String _query = "";
  String? _category;
  String? _tag;

  List<Recipe> get _filtered {
    return kRecipes.where((Recipe recipe) {
      final bool categoryOk = _category == null || recipe.category == _category;
      final bool tagOk = _tag == null || recipe.tags.contains(_tag);
      return categoryOk && tagOk && recipe.matchesQuery(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<Recipe> recipes = _filtered;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (String value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: "دوّر باسم الأكلة أو مكون عندك…",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
        ),
        // صفوف الفلترة من غير ارتفاع ثابت: الشيبس بتاخد ارتفاعها
        // الطبيعي مع خط Cairo وحجم خط المستخدم، والصف بيتمدد معاها.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: <Widget>[
              _categoryChip(null, "الكل"),
              for (final String category in RecipeCategory.all)
                _categoryChip(category, category),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: <Widget>[
              _tagChip(null, "كل اللمحات"),
              for (final String tag in RecipeTag.all) _tagChip(tag, tag),
            ],
          ),
        ),
        Expanded(
          child: recipes.isEmpty
              ? const Center(child: Text("مفيش وصفات مطابقة، جرّب كلمة تانية"))
              : RecipeGrid(
                  recipes: recipes,
                  isFavorite: (Recipe recipe) =>
                      widget.state.isFavorite(recipe.id),
                  onFavoriteTap: (Recipe recipe) =>
                      widget.state.toggleFavorite(recipe.id),
                  onTap: (Recipe recipe) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) => RecipeDetailScreen(
                          recipe: recipe,
                          state: widget.state,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _tagChip(String? value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: ChoiceChip(
        avatar: value == null ? null : const Icon(Icons.local_offer, size: 16),
        label: Text(label),
        selected: _tag == value,
        onSelected: (_) => setState(() => _tag = value),
      ),
    );
  }

  Widget _categoryChip(String? value, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == value,
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }
}

import "dart:math" as math;

import "package:flutter/material.dart";

import "../models/recipe.dart";
import "recipe_card.dart";

/// شبكة وصفات متجاوبة: عدد الأعمدة وارتفاع الكارت بيتحسبوا من عرض
/// الشاشة وحجم الخط، عشان الكارت يبقى على قد محتواه من غير فراغ كبير
/// تحت، ومن غير فيضان لما الخط يكبر.
class RecipeGrid extends StatelessWidget {
  const RecipeGrid({
    super.key,
    required this.recipes,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
  });

  final List<Recipe> recipes;
  final bool Function(Recipe recipe) isFavorite;
  final void Function(Recipe recipe) onFavoriteTap;
  final void Function(Recipe recipe) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double padding = 16;
        const double spacing = 12;
        final double innerWidth =
            math.max(0, constraints.maxWidth - padding * 2);
        final int columns = constraints.maxWidth < 520
            ? 2
            : constraints.maxWidth < 820
                ? 3
                : 4;
        final double cardWidth =
            (innerWidth - spacing * (columns - 1)) / columns;
        final double imageHeight = (cardWidth * 0.52).clamp(76.0, 112.0);
        final double textScale =
            MediaQuery.textScalerOf(context).scale(10) / 10;

        // ارتفاع المحتوى النصي الفعلي في الكارت: عنوان سطر واحد،
        // صف وقت/سعرات واحد، وصف لمحات واحد (النص الطويل بيختصر
        // أفقيًا بدل ما يلف ويغيّر ارتفاع الكارت).
        final double contentHeight = 16 + // حشو المحتوى فوق وتحت
            16 * 1.45 * textScale + // العنوان
            4 +
            13 * 1.55 * textScale + // الوقت والسعرات
            4 +
            (11 * 1.65 * textScale + 8); // اللمحات مع حشوها الرأسي
        final double cardHeight = imageHeight + contentHeight + 2;

        return GridView.builder(
          padding: const EdgeInsets.all(padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: cardHeight,
          ),
          itemCount: recipes.length,
          itemBuilder: (BuildContext context, int index) {
            final Recipe recipe = recipes[index];
            return RecipeCard(
              recipe: recipe,
              isFavorite: isFavorite(recipe),
              imageHeight: imageHeight,
              onFavoriteTap: () => onFavoriteTap(recipe),
              onTap: () => onTap(recipe),
            );
          },
        );
      },
    );
  }
}

import "package:flutter/material.dart";

import "../models/recipe.dart";
import "../theme/app_theme.dart";

/// صورة الوصفة من الإنترنت، مع الترويسة الملونة والأيقونة كبديل
/// أثناء التحميل أو عند غياب الاتصال أو فشل تحميل الصورة.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.recipe,
    required this.height,
    required this.iconSize,
    this.useThumbnail = false,
  });

  final Recipe recipe;
  final double height;
  final double iconSize;

  /// البطاقات بتستخدم نسخة أصغر، وشاشة التفاصيل بتستخدم الصورة الأكبر.
  final bool useThumbnail;

  @override
  Widget build(BuildContext context) {
    final String? imageUrl =
        useThumbnail ? recipe.thumbnailImageUrl : recipe.imageUrl;
    final Widget placeholder = _placeholder();

    return SizedBox(
      height: height,
      width: double.infinity,
      child: imageUrl == null
          ? placeholder
          : Image.network(
              imageUrl,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: "صورة ${recipe.title}",
              loadingBuilder: (
                BuildContext context,
                Widget child,
                ImageChunkEvent? loadingProgress,
              ) {
                if (loadingProgress == null) return child;
                return placeholder;
              },
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return placeholder;
              },
            ),
    );
  }

  Widget _placeholder() {
    final Color headerColor = Color(recipe.colorValue);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            headerColor,
            headerColor.withValues(alpha: 0.65),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Center(
        child: Icon(
          recipeIcon(recipe),
          size: iconSize,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
    );
  }
}

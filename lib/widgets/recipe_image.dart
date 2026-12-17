import "package:flutter/material.dart";

import "../models/recipe.dart";
import "../theme/app_theme.dart";

/// صورة الوصفة المحلية المدمجة في التطبيق (أوفلاين)، مع سلسلة بدائل:
/// الأصل المحلي أولًا، وبعده رابط Pexels، وبعده الترويسة الملونة
/// والأيقونة. كده لو ملفات الصور مش موجودة في نسخة منشورة،
/// التطبيق بيكمل عادي ومش بيقع.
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

  /// البطاقات بتستخدم نسخة أصغر من رابط البديل، والتفاصيل النسخة الأكبر.
  /// الصورة المحلية واحدة مضغوطة للاتنين.
  final bool useThumbnail;

  @override
  Widget build(BuildContext context) {
    final String? imageUrl =
        useThumbnail ? recipe.thumbnailImageUrl : recipe.imageUrl;
    final String? assetPath = recipe.imageAssetPath;
    final Widget placeholder = _placeholder();

    final Widget networkOrPlaceholder = imageUrl == null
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
          );

    return SizedBox(
      height: height,
      width: double.infinity,
      child: assetPath == null
          ? networkOrPlaceholder
          : Image.asset(
              assetPath,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: "صورة ${recipe.title}",
              frameBuilder: (
                BuildContext context,
                Widget child,
                int? frame,
                bool wasSynchronouslyLoaded,
              ) {
                if (wasSynchronouslyLoaded || frame != null) return child;
                return placeholder;
              },
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return networkOrPlaceholder;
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

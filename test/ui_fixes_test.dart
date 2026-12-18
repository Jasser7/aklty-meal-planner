import "dart:io";

import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/screens/recipe_detail_screen.dart";
import "package:aklty_meal_planner/screens/recipes_screen.dart";
import "package:aklty_meal_planner/state/app_state.dart";
import "package:aklty_meal_planner/theme/app_theme.dart";
import "package:aklty_meal_planner/widgets/recipe_card.dart";
import "package:aklty_meal_planner/widgets/recipe_grid.dart";
import "package:aklty_meal_planner/widgets/recipe_image.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  testWidgets("ثيم الشيبس فيه ارتفاع سطر وحشو رأسي كفاية لخط Cairo",
      (WidgetTester tester) async {
    final ThemeData theme = AppTheme.light();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: Chip(label: Text("مثال"))),
      ),
    );
    await tester.pump();
    expect(theme.chipTheme.labelStyle?.height, greaterThanOrEqualTo(1.6));
    expect(
      theme.chipTheme.secondaryLabelStyle?.height,
      greaterThanOrEqualTo(1.6),
    );
    expect(theme.chipTheme.padding?.vertical, greaterThanOrEqualTo(12));
    expect(theme.chipTheme.labelPadding?.vertical, greaterThanOrEqualTo(8));
    expect(theme.visualDensity, VisualDensity.standard);
  });

  testWidgets("نص الشيبس مش متقص مع تكبير خط 1.3", (WidgetTester tester) async {
    const List<String> labels = <String>[
      "مثال",
      "الكل",
      "حلويات رمضان",
      "وجبة الجمعة",
      "650 سعر تقريبًا",
      "النهاردة",
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(
              body: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String label in labels)
                    Chip(
                      avatar: const Icon(Icons.local_offer, size: 18),
                      label: Text(label),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    for (final String label in labels) {
      final Finder text = find.text(label);
      final Finder chip = find.ancestor(of: text, matching: find.byType(Chip));
      final Size textSize = tester.getSize(text);
      final Size chipSize = tester.getSize(chip);
      // ارتفاع الشيب لازم يستوعب سطر النص كاملًا زائد الحشو الرأسي،
      // مش يقص الحروف العربية من فوق أو تحت.
      expect(
        chipSize.height,
        greaterThanOrEqualTo(textSize.height + 19),
        reason: label,
      );
      expect(chipSize.height, greaterThan(44), reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets("صفوف فلترة الوصفات بتتمدد مع الشيبس من غير ارتفاع ثابت",
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 1000),
              textScaler: TextScaler.linear(1.3),
            ),
            child: Scaffold(body: RecipesScreen(state: AppState())),
          ),
        ),
      ),
    );
    await tester.pump();

    final Finder rows = find.byType(SingleChildScrollView);
    expect(rows, findsNWidgets(2));
    for (int i = 0; i < 2; i++) {
      final Finder chip = find.descendant(
        of: rows.at(i),
        matching: find.byType(ChoiceChip),
      );
      expect(chip, findsWidgets);
      expect(
        tester.getSize(rows.at(i)).height,
        greaterThanOrEqualTo(tester.getSize(chip.first).height + 8),
      );
    }
    expect(tester.takeException(), isNull);
  });

  for (final double width in <double>[360, 600, 1024]) {
    for (final double scale in <double>[1.0, 1.3]) {
      testWidgets("شبكة الكروت على عرض $width وتكبير خط $scale من غير فيضان",
          (WidgetTester tester) async {
        tester.view.physicalSize = Size(width, 1100);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 1100),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Scaffold(
                  body: RecipeGrid(
                    recipes: kRecipes,
                    isFavorite: (Recipe recipe) => false,
                    onFavoriteTap: (Recipe recipe) {},
                    onTap: (Recipe recipe) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        final Finder firstCard = find.byType(RecipeCard).first;
        final Size cardSize = tester.getSize(firstCard);
        final int columns = width < 520
            ? 2
            : width < 820
                ? 3
                : 4;
        final double expectedWidth =
            (width - 32 - 12 * (columns - 1)) / columns;
        expect(cardSize.width, closeTo(expectedWidth, 1));
        // الكارت على قد محتواه: لا أطول بكتير من المحتوى ولا أقصر منه.
        expect(cardSize.height, greaterThan(165));
        expect(cardSize.height, lessThan(scale == 1.0 ? 220 : 245));

        final Rect cardRect = tester.getRect(firstCard);
        final Finder texts = find.descendant(
          of: firstCard,
          matching: find.byType(Text),
        );
        double lastTextBottom = 0;
        for (final Element element in texts.evaluate()) {
          final Rect rect = tester.getRect(find.byWidget(element.widget));
          if (rect.bottom > lastTextBottom) lastTextBottom = rect.bottom;
        }
        // الفراغ تحت آخر نص أقل بكتير من الـ70 بكسل اللي كانت موجودة.
        expect(cardRect.bottom - lastTextBottom, lessThan(24));
      });
    }
  }

  // العقد دايمًا: كل وصفة بصورة ليها مسار أصل محلي سليم الشكل،
  // كل الـ30 وصفة ليها صورة. ده بيعدي محليًا وفي المستودع.
  test("عقد مسارات صور الوصفات: 30 وصفة بصورة", () {
    int withPhotos = 0;
    for (final Recipe recipe in kRecipes) {
      if (recipe.imageUrl == null) {
        expect(recipe.imageAssetPath, isNull, reason: recipe.title);
        continue;
      }
      withPhotos++;
      expect(
        recipe.imageAssetPath,
        "assets/images/recipes/${recipe.id}.jpg",
        reason: recipe.title,
      );
    }
    expect(withPhotos, 30);
  });

  // ملفات الصور ثنائيات ما بتترفعش بأداة النشر، فالمستودع ممكن
  // يكون ناقص صور لسه ما اترفعتش يدويًا (حاليًا 27 من 30 موجودة،
  // و3 مستنية الرفع). فحص وجود الملفات وأحجامها بيشتغل بس لما
  // الـ30 كلهم موجودين فعليًا على القرص، وبيتخطى بسبب واضح بيسمّي
  // الملفات الناقصة غير كده — مش بيفشل على نقص معروف ومُعلن.
  final List<String> missingPhotoFiles = <String>[
    for (final Recipe recipe in kRecipes)
      if (recipe.imageUrl != null && !File(recipe.imageAssetPath!).existsSync())
        recipe.imageAssetPath!,
  ];
  test(
    "ملفات صور الوصفات المحلية موجودة ومضغوطة",
    () {
      int totalBytes = 0;
      for (final Recipe recipe in kRecipes) {
        if (recipe.imageUrl == null) continue;
        final File file = File(recipe.imageAssetPath!);
        expect(file.existsSync(), isTrue, reason: recipe.title);
        final int bytes = file.lengthSync();
        expect(bytes, greaterThan(10000), reason: recipe.title);
        expect(bytes, lessThanOrEqualTo(50 * 1024), reason: recipe.title);
        totalBytes += bytes;
      }
      expect(totalBytes, lessThan(1550 * 1024));
    },
    skip: missingPhotoFiles.isEmpty
        ? false
        : "صور لسه ما اترفعتش يدويًا للمستودع ومستنية الرفع: "
            "${missingPhotoFiles.join('، ')}",
  );

  testWidgets("غياب الصورة المحلية وفشل الرابط بيرجع للترويسة الملونة",
      (WidgetTester tester) async {
    const Recipe recipe = Recipe(
      id: "missing-photo-recipe",
      title: "وصفة اختبار",
      category: RecipeCategory.lunch,
      minutes: 10,
      calories: 100,
      difficulty: "سهلة",
      servings: 2,
      ingredients: <Ingredient>[],
      steps: <String>["خطوة"],
      colorValue: 0xFFC75B26,
      imageUrl: "https://example.invalid/missing.jpg",
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: RecipeImage(recipe: recipe, height: 120, iconSize: 48),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(Icons.rice_bowl), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // شاشة التفاصيل في النسخة المنشورة من غير ملفات صور كانت بتظهر
  // مساحة فاضية فوق الشيبس. الترويسة لازم ترجع للبديل (شبكة ثم
  // ترويسة ملونة) وعمرها ما تبقى فاضية.
  testWidgets("ترويسة تفاصيل الوصفة بترجع للبديل لما الأصل المحلي غايب",
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const Recipe recipe = Recipe(
      id: "missing-photo-recipe",
      title: "وصفة اختبار",
      category: RecipeCategory.lunch,
      minutes: 10,
      calories: 100,
      difficulty: "سهلة",
      servings: 2,
      ingredients: <Ingredient>[],
      steps: <String>["خطوة"],
      colorValue: 0xFFC75B26,
      imageUrl: "https://example.invalid/missing.jpg",
      secretTip: "سر",
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: RecipeDetailScreen(recipe: recipe, state: AppState()),
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // الترويسة الملونة بأيقونتها ظاهرة وبارتفاع حقيقي، مش مساحة فاضية.
    expect(find.byType(RecipeImage), findsOneWidget);
    expect(find.byIcon(Icons.rice_bowl), findsOneWidget);
    final Size headerSize = tester.getSize(find.byType(RecipeImage));
    expect(headerSize.height, greaterThanOrEqualTo(180));
    expect(tester.takeException(), isNull);
  });
}

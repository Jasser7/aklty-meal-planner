import "package:aklty_meal_planner/data/recipes_data.dart";
import "package:aklty_meal_planner/models/recipe.dart";
import "package:aklty_meal_planner/state/shopping.dart";
import "package:flutter_test/flutter_test.dart";

/// وصفة صغيرة للاختبارات من غير ما نحتاج بيانات كاملة.
Recipe _recipe({
  String id = "test",
  String title = "وصفة اختبار",
  String category = RecipeCategory.lunch,
  List<Ingredient> ingredients = const <Ingredient>[],
}) {
  return Recipe(
    id: id,
    title: title,
    category: category,
    minutes: 10,
    calories: 100,
    difficulty: "سهلة",
    servings: 1,
    ingredients: ingredients,
    steps: const <String>["خطوة واحدة"],
    colorValue: 0xFF000000,
  );
}

void main() {
  group("بيانات الوصفات", () {
    test("فيه 30 وصفة وكلها كاملة البيانات", () {
      expect(kRecipes.length, 30);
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

    test("كل وصفة ليها سر طعم ولمحة محلية واحدة على الأقل", () {
      for (final Recipe recipe in kRecipes) {
        expect(recipe.secretTip.trim(), isNotEmpty, reason: recipe.id);
        expect(recipe.tags, isNotEmpty, reason: recipe.id);
        expect(recipe.tags.toSet().length, recipe.tags.length,
            reason: recipe.id);
        for (final String tag in recipe.tags) {
          expect(RecipeTag.all, contains(tag), reason: recipe.id);
        }
      }
    });

    test("التصنيفات تكفي أسبوع 21 خانة من غير تكرار إجباري", () {
      int count(String category) =>
          kRecipes.where((Recipe recipe) => recipe.category == category).length;

      expect(count(RecipeCategory.breakfast), greaterThanOrEqualTo(7));
      expect(count(RecipeCategory.lunch), greaterThanOrEqualTo(7));
      expect(count(RecipeCategory.dinner), greaterThanOrEqualTo(7));
      expect(count(RecipeCategory.dessert), greaterThanOrEqualTo(3));
    });

    test("وحدات المكونات الأساسية ثابتة عبر الوصفات القديمة والجديدة", () {
      const Map<String, Set<String>> canonicalUnits = <String, Set<String>>{
        "بصل": <String>{"حبة"},
        "ثوم": <String>{"فص"},
        "لبن": <String>{"لتر"},
        "سمنة": <String>{"معلقة كبيرة"},
        "بيض": <String>{"حبة"},
        "طماطم": <String>{"حبة", "كيلو"},
        "رز": <String>{"كوباية"},
        "فراخ": <String>{"حبة"},
        "سمك": <String>{"حبة"},
        "لحمة": <String>{"جرام"},
        "لحمة مفرومة": <String>{"جرام"},
        "عيش بلدي": <String>{"رغيف"},
      };

      for (final Recipe recipe in kRecipes) {
        for (final Ingredient ingredient in recipe.ingredients) {
          final Set<String>? allowed = canonicalUnits[ingredient.name];
          if (allowed != null) {
            expect(allowed, contains(ingredient.unit),
                reason: "${recipe.id}: ${ingredient.name}");
          }
          expect(ingredient.quantity, greaterThan(0),
              reason: "${recipe.id}: ${ingredient.name}");
          expect(ingredient.unit.trim(), isNotEmpty,
              reason: "${recipe.id}: ${ingredient.name}");
        }
      }
    });

    test("المشتريات بتجمع بين وصفة قديمة ووصفة جديدة بنفس الوحدة", () {
      final List<ShoppingItem> items = aggregateShoppingList(<Recipe>[
        recipeById("ful-medames")!,
        recipeById("taamia")!,
        recipeById("shakshuka")!,
        recipeById("eggs-basturma")!,
        recipeById("koshari")!,
        recipeById("toasted-pasta")!,
      ]);

      ShoppingItem item(String name, String unit) => items.firstWhere(
            (ShoppingItem item) => item.name == name && item.unit == unit,
          );

      expect(item("عيش بلدي", "رغيف").quantity, 10);
      expect(item("عيش بلدي", "رغيف").times, 3);
      expect(item("بيض", "حبة").quantity, 8);
      expect(item("بيض", "حبة").times, 2);
      expect(item("طماطم", "كيلو").quantity, 2);
      expect(item("طماطم", "كيلو").times, 2);
    });

    test("البحث بيشتغل بالاسم وبالمكونات", () {
      final Recipe koshari = recipeById("koshari")!;
      expect(koshari.matchesQuery("كشري"), isTrue);
      expect(koshari.matchesQuery("عدس"), isTrue);
      expect(koshari.matchesQuery("سمك"), isFalse);
      expect(koshari.matchesQuery(""), isTrue);
    });
  });

  group("تظبيط العربي normalizeArabic", () {
    test("بيوحّد الهمزات أ إ آ إلى ا", () {
      expect(normalizeArabic("أرز"), "ارز");
      expect(normalizeArabic("إفطار"), "افطار");
      expect(normalizeArabic("آيس كريم"), "ايس كريم");
    });

    test("بيحوّل ة إلى ه وى إلى ي", () {
      expect(normalizeArabic("شوربة"), "شوربه");
      expect(normalizeArabic("على"), "علي");
    });

    test("بيشيل التشكيل", () {
      expect(normalizeArabic("شُورْبَة"), "شوربه");
      expect(normalizeArabic("أَرُزّ"), "ارز");
    });

    test("بيقصّ المسافات وبيقلّص المتكرر منها", () {
      expect(normalizeArabic("  شوربة   عدس  "), "شوربه عدس");
      expect(normalizeArabic(""), "");
      expect(normalizeArabic("   "), "");
    });
  });

  group("البحث matchesQuery", () {
    final Recipe soup = _recipe(
      title: "شوربة عدس",
      ingredients: const <Ingredient>[
        Ingredient(name: "أرز", quantity: 1, unit: "كوب"),
        Ingredient(name: "طماطم", quantity: 1, unit: "كيلو", note: "للصلصة"),
      ],
    );
    final Recipe feteer = _recipe(title: "فطير مشلتت");

    test("ة وه بيتلاقوا في الاتجاهين", () {
      expect(soup.matchesQuery("شوربه"), isTrue);
      expect(soup.matchesQuery("شوربة"), isTrue);
    });

    test("الهمزة مش شرط في البحث", () {
      expect(soup.matchesQuery("ارز"), isTrue);
      expect(soup.matchesQuery("أرز"), isTrue);
    });

    test("كلمة بحث أطول من كلمة الوصفة بتطابقها", () {
      expect(feteer.matchesQuery("فطيره"), isTrue);
    });

    test("بحث بالتشكيل بيلاقي النص العادي", () {
      expect(soup.matchesQuery("شُورْبَة"), isTrue);
    });

    test("كل كلمات البحث لازم تتطابق", () {
      expect(soup.matchesQuery("شوربه عدس"), isTrue);
      expect(soup.matchesQuery("شوربه سمك"), isFalse);
      expect(soup.matchesQuery("سمك"), isFalse);
      expect(soup.matchesQuery(""), isTrue);
      expect(soup.matchesQuery("   "), isTrue);
    });

    test("البحث بيشمل التصنيف وملحوظات المكونات", () {
      expect(soup.matchesQuery("غدا"), isTrue);
      expect(soup.matchesQuery("صلصه"), isTrue);
    });
  });

  group("عرض الكمية formatQuantity", () {
    test("الأعداد الصحيحة من غير كسور", () {
      expect(formatQuantity(2.0), "2");
      expect(formatQuantity(500), "500");
      expect(formatQuantity(0), "0");
    });

    test("الكسور المشهورة برموزها", () {
      expect(formatQuantity(0.25), "¼");
      expect(formatQuantity(0.5), "½");
      expect(formatQuantity(0.75), "¾");
      expect(formatQuantity(1.5), "1½");
      expect(formatQuantity(2.25), "2¼");
    });

    test("كسور تانية بتفضل عشرية من غير ضوضاء", () {
      expect(formatQuantity(0.33), "0.33");
      expect(formatQuantity(1.2), "1.2");
      expect(formatQuantity(2.9999999), "3");
    });
  });

  group("نص عرض المكون Ingredient.label", () {
    test("الاسم والكمية والوحدة", () {
      const Ingredient tomato =
          Ingredient(name: "طماطم", quantity: 3, unit: "حبة");
      expect(tomato.label, "طماطم — 3 حبة");
      expect(tomato.key, "طماطم|حبة");
    });

    test("الملحوظة بتظهر بين قوسين", () {
      const Ingredient tomato = Ingredient(
        name: "طماطم",
        quantity: 1,
        unit: "كيلو",
        note: "للصلصة",
      );
      expect(tomato.label, "طماطم — 1 كيلو (للصلصة)");
    });

    test("كمية صفر أو أقل يعني الاسم بس", () {
      const Ingredient salt = Ingredient(name: "ملح", quantity: 0, unit: "رشة");
      expect(salt.label, "ملح");
      const Ingredient pepper = Ingredient(
        name: "فلفل أسود",
        quantity: 0,
        unit: "رشة",
        note: "حسب الرغبة",
      );
      expect(pepper.label, "فلفل أسود (حسب الرغبة)");
    });
  });

  group("قائمة المشتريات", () {
    test("بتجمّع المكونات المتكررة وبتجمع كمياتها وبتعدّها", () {
      final Recipe ful = recipeById("ful-medames")!;
      final Recipe shakshuka = recipeById("shakshuka")!;
      final List<ShoppingItem> items = aggregateShoppingList(<Recipe>[
        ful,
        shakshuka,
        ful,
      ]);

      final ShoppingItem fulItem = items.firstWhere(
        (ShoppingItem item) => item.name == "فول مدمس" && item.unit == "علبة",
      );
      expect(fulItem.quantity, 2);
      expect(fulItem.times, 2);
      expect(fulItem.label, "فول مدمس — 2 علبة");

      final ShoppingItem eggs = items.firstWhere(
        (ShoppingItem item) => item.name == "بيض" && item.unit == "حبة",
      );
      expect(eggs.quantity, 4);
      expect(eggs.times, 1);
      expect(eggs.label, "بيض — 4 حبة");
    });

    test("نفس المكون والوحدة بيتجمعوا عبر الوصفات والوحدات المختلفة منفصلة",
        () {
      final Recipe first = _recipe(
        id: "first",
        ingredients: const <Ingredient>[
          Ingredient(name: "طماطم", quantity: 3, unit: "حبة"),
          Ingredient(name: "أرز", quantity: 1, unit: "كوب"),
        ],
      );
      final Recipe second = _recipe(
        id: "second",
        ingredients: const <Ingredient>[
          Ingredient(name: "طماطم", quantity: 2, unit: "حبة"),
          Ingredient(name: "طماطم", quantity: 0.5, unit: "كيلو"),
          Ingredient(name: "ارز", quantity: 2, unit: "كوب"),
        ],
      );

      final List<ShoppingItem> items =
          aggregateShoppingList(<Recipe>[first, second]);

      final List<ShoppingItem> tomatoes =
          items.where((ShoppingItem item) => item.name == "طماطم").toList();
      expect(tomatoes.length, 2);

      final ShoppingItem tomatoPieces =
          tomatoes.firstWhere((ShoppingItem item) => item.unit == "حبة");
      expect(tomatoPieces.quantity, 5);
      expect(tomatoPieces.times, 2);
      expect(tomatoPieces.label, "طماطم — 5 حبة");

      final ShoppingItem tomatoKilos =
          tomatoes.firstWhere((ShoppingItem item) => item.unit == "كيلو");
      expect(tomatoKilos.quantity, 0.5);
      expect(tomatoKilos.times, 1);
      expect(tomatoKilos.label, "طماطم — ½ كيلو");

      // اختلاف الهمزة مش بيمنع التجميع، واسم العرض هو أول اسم ظهر.
      final ShoppingItem rice =
          items.firstWhere((ShoppingItem item) => item.unit == "كوب");
      expect(rice.name, "أرز");
      expect(rice.quantity, 3);
      expect(rice.times, 2);
      expect(rice.key, "ارز|كوب");
    });

    test("المكون المتكرر في نفس الوصفة كميته بتتجمع والوصفة بتتحسب مرة", () {
      final Recipe recipe = _recipe(
        ingredients: const <Ingredient>[
          Ingredient(name: "طماطم", quantity: 1, unit: "كيلو", note: "للصلصة"),
          Ingredient(
              name: "طماطم", quantity: 0.5, unit: "كيلو", note: "للسلطة"),
        ],
      );

      final List<ShoppingItem> items = aggregateShoppingList(<Recipe>[recipe]);

      expect(items.length, 1);
      expect(items.single.quantity, 1.5);
      expect(items.single.times, 1);
    });

    test("القائمة مرتبة بالاسم وبعدين بالوحدة", () {
      final Recipe recipe = _recipe(
        ingredients: const <Ingredient>[
          Ingredient(name: "طماطم", quantity: 1, unit: "كيلو"),
          Ingredient(name: "بصل", quantity: 2, unit: "حبة"),
          Ingredient(name: "طماطم", quantity: 3, unit: "حبة"),
        ],
      );

      final List<ShoppingItem> items = aggregateShoppingList(<Recipe>[recipe]);

      expect(
        items.map((ShoppingItem item) => "${item.name}|${item.unit}").toList(),
        <String>["بصل|حبة", "طماطم|حبة", "طماطم|كيلو"],
      );
    });

    test("خطة فاضية يعني قائمة فاضية", () {
      expect(aggregateShoppingList(const <Recipe>[]), isEmpty);
    });
  });
}

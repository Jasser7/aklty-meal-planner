/// بيظبط النص العربي للمقارنة والبحث: بيوحّد الهمزات (أ إ آ ← ا)،
/// وبيحوّل ة إلى ه وى إلى ي، وبيشيل التشكيل، وبيقلّص المسافات المتكررة
/// لمسافة واحدة وبيقصّ المسافات من الطرفين.
String normalizeArabic(String input) {
  final StringBuffer buffer = StringBuffer();
  for (final int rune in input.runes) {
    // التشكيل (الفتحة والضمة والكسرة والسكون والشدة والتنوين...) والألف الخنجرية.
    if ((rune >= 0x064B && rune <= 0x0652) || rune == 0x0670) {
      continue;
    }
    switch (rune) {
      case 0x0623: // أ
      case 0x0625: // إ
      case 0x0622: // آ
        buffer.writeCharCode(0x0627); // ا
      case 0x0629: // ة
        buffer.writeCharCode(0x0647); // ه
      case 0x0649: // ى
        buffer.writeCharCode(0x064A); // ي
      default:
        buffer.writeCharCode(rune);
    }
  }
  return buffer.toString().trim().replaceAll(RegExp(r"\s+"), " ");
}

/// بيعرض الكمية بشكل مقروء: من غير ".0" في الآخر، والكسور المشهورة
/// بتتكتب برموزها (¼ و½ و¾) حتى مع عدد صحيح قبلها زي 1½.
/// الكمية بتتقرب لخانتين عشريتين الأول عشان نتفادى ضوضاء الفاصلة العائمة.
String formatQuantity(double quantity) {
  final int totalCents = (quantity * 100).round();
  final String sign = totalCents < 0 ? "-" : "";
  final int absCents = totalCents.abs();
  final int whole = absCents ~/ 100;
  final int remainder = absCents % 100;

  if (remainder == 0) {
    return "$sign$whole";
  }
  const Map<int, String> fractions = <int, String>{
    25: "¼",
    50: "½",
    75: "¾",
  };
  final String? fraction = fractions[remainder];
  if (fraction != null) {
    return whole == 0 ? "$sign$fraction" : "$sign$whole$fraction";
  }
  String decimals = remainder.toString().padLeft(2, "0");
  while (decimals.endsWith("0")) {
    decimals = decimals.substring(0, decimals.length - 1);
  }
  return "$sign$whole.$decimals";
}

/// مكوّن واحد في وصفة: اسم أساسي وكمية ووحدة، وملحوظة تحضير اختيارية.
class Ingredient {
  const Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
    this.note,
  });

  /// الاسم الأساسي للمكون، زي «طماطم».
  final String name;

  /// الكمية، زي 3 أو 0.5 أو 500. صفر أو أقل يعني من غير كمية محددة.
  final double quantity;

  /// وحدة القياس، زي «حبة» أو «كيلو» أو «معلقة كبيرة» أو «رشة».
  final String unit;

  /// ملحوظة تحضير اختيارية، زي «مقطعة» أو «للصلصة».
  final String? note;

  /// مفتاح التجميع والمقارنة: الاسم بعد التظبيط مع الوحدة.
  String get key => "${normalizeArabic(name)}|$unit";

  /// نص العرض، زي «طماطم — 3 حبة» أو «طماطم — 1 كيلو (للصلصة)».
  /// لو الكمية صفر أو أقل بيظهر الاسم بس (ومعاه الملحوظة لو موجودة).
  String get label {
    final String noteSuffix =
        (note == null || note!.trim().isEmpty) ? "" : " (${note!.trim()})";
    if (quantity <= 0) {
      return "$name$noteSuffix";
    }
    final String unitSuffix = unit.trim().isEmpty ? "" : " ${unit.trim()}";
    return "$name — ${formatQuantity(quantity)}$unitSuffix$noteSuffix";
  }
}

/// تصنيفات الوصفات في التطبيق.
class RecipeCategory {
  static const String breakfast = "فطار";
  static const String lunch = "غدا";
  static const String dinner = "عشا";
  static const String dessert = "حلويات";

  static const List<String> all = <String>[breakfast, lunch, dinner, dessert];
}

/// لمحات محلية تساعد في اختيار الوصفة حسب المناسبة أو طبيعتها.
class RecipeTag {
  static const String fridayMeal = "وجبة الجمعة";
  static const String gathering = "عزومة";
  static const String ramadanDesserts = "حلويات رمضان";
  static const String economical = "اقتصادي";
  static const String quick = "سريع";
  static const String light = "خفيف";

  static const List<String> all = <String>[
    fridayMeal,
    gathering,
    ramadanDesserts,
    economical,
    quick,
    light,
  ];
}

/// وصفة واحدة بكل بياناتها.
class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.minutes,
    required this.calories,
    required this.difficulty,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.colorValue,
    this.imageUrl,
    this.secretTip = "",
    this.tags = const <String>[],
  });

  final String id;
  final String title;
  final String category;

  /// وقت التحضير والطبخ بالدقائق.
  final int minutes;

  /// سعرات تقريبية للحصة الواحدة.
  final int calories;

  /// سهلة / متوسطة / محتاجة صبر
  final String difficulty;

  final int servings;
  final List<Ingredient> ingredients;
  final List<String> steps;

  /// لون ترويسة البطاقة (ARGB)، وبيظهر كبديل لو الصورة مش متاحة.
  final int colorValue;

  /// رابط صورة الوصفة من Pexels بعرض 800، أو null لو مفيش صورة مطابقة.
  /// الرابط بديل احتياطي بس؛ الصورة الأساسية محلية في أصول التطبيق
  /// عشان تشتغل أوفلاين ومن غير طلبات شبكة.
  final String? imageUrl;

  /// مسار الصورة المحلية المدمجة في التطبيق، أو null لو مفيش صورة.
  /// لو الملف مش موجود في النسخة المنشورة، الواجهة بترجع لرابط
  /// الإنترنت وبعدين للترويسة الملونة، فالديمو ما بيقعش.
  String? get imageAssetPath =>
      imageUrl == null ? null : "assets/images/recipes/$id.jpg";

  /// نسخة أصغر من الصورة لبطاقات الوصفات لتقليل استهلاك البيانات.
  String? get thumbnailImageUrl => imageUrl?.replaceFirst("w=800", "w=400");

  /// جملة واحدة بصوت اللي بيطبخها: سر الطعم اللي بيفرق فعلًا.
  final String secretTip;

  /// لمحات محلية زي «وجبة الجمعة» و«اقتصادي» و«سريع».
  final List<String> tags;

  /// البحث في اسم الوصفة وتصنيفها وأسماء مكوناتها وملحوظاتها،
  /// بعد تظبيط العربي في الطرفين عشان «شوربه» تلاقي «شوربة» و«ارز» تلاقي «أرز».
  /// كل كلمة في البحث لازم تلاقي كلمة مطابقة ليها: يا إما الكلمة اللي بندوّر
  /// فيها تحتوي كلمة البحث، يا إما كلمة البحث تبدأ بالكلمة اللي بندوّر فيها
  /// (عشان «فطيره» تلاقي «فطير»).
  bool matchesQuery(String query) {
    final String normalizedQuery = normalizeArabic(query);
    if (normalizedQuery.isEmpty) return true;

    final List<String> haystackWords = <String>[];
    void addWords(String text) {
      final String normalized = normalizeArabic(text);
      if (normalized.isEmpty) return;
      haystackWords.addAll(normalized.split(" "));
    }

    addWords(title);
    addWords(category);
    for (final String tag in tags) {
      addWords(tag);
    }
    for (final Ingredient ingredient in ingredients) {
      addWords(ingredient.name);
      if (ingredient.note != null) {
        addWords(ingredient.note!);
      }
    }

    return normalizedQuery.split(" ").every((String token) {
      return haystackWords.any(
        (String word) => word.contains(token) || token.startsWith(word),
      );
    });
  }
}

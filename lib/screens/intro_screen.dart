import "package:flutter/material.dart";

/// شاشة مثال توضيحي بتظهر أول مرة بس: بتوري المستخدم التطبيق بيشتغل
/// إزاي بأمثلة موسومة «مثال»، والأمثلة دي للعرض فقط ومش بتتحفظ أبدًا.
/// بعدها المستخدم بيبدأ بخطة ومفضلة وقائمة مشتريات فاضية تمامًا.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  /// بتتنادى لما المستخدم يخلّص المثال أو يتخطاه.
  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroPage {
  const _IntroPage({
    required this.icon,
    required this.title,
    required this.body,
    required this.example,
  });

  final IconData icon;
  final String title;
  final String body;
  final String example;
}

const List<_IntroPage> _pages = <_IntroPage>[
  _IntroPage(
    icon: Icons.restaurant_menu,
    title: "تصفّح الوصفات",
    body: "هتلاقي وصفات عربية ومصرية جاهزة بالمكونات وخطوات التحضير، "
        "وتقدر تدوّر باسم الأكلة أو بمكون موجود عندك في البيت.",
    example: "كشري مصري — غدا • ٦٠ دقيقة • ٦٥٠ سعرة تقريبًا",
  ),
  _IntroPage(
    icon: Icons.calendar_month,
    title: "خطّط أسبوعك",
    body: "اختار وصفة لفطار وغدا وعشا كل يوم في الأسبوع، "
        "وخطتك بتتحفظ على جهازك وترجعلها في أي وقت.",
    example: "السبت — فطار: فول مدمس • غدا: ملوخية بالفراخ • عشا: شوربة عدس",
  ),
  _IntroPage(
    icon: Icons.shopping_basket,
    title: "قائمة مشتريات تلقائية",
    body: "مكونات وصفات الأسبوع بتتجمع لوحدها في قائمة مشتريات واحدة، "
        "وتعلّم على اللي اشتريته وانت في السوق.",
    example: "طماطم (في ٣ وصفات) • بصل (في وصفتين) • أرز",
  ),
];

class _IntroScreenState extends State<IntroScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isLast = _page == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: widget.onDone,
                child: const Text("تخطي"),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (int value) => setState(() => _page = value),
                itemBuilder: (BuildContext context, int index) {
                  final _IntroPage page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            page.icon,
                            size: 44,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page.body,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 24),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: <Widget>[
                                Chip(
                                  avatar:
                                      const Icon(Icons.info_outline, size: 18),
                                  label: const Text("مثال"),
                                  backgroundColor: scheme.secondaryContainer,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  page.example,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "دي بيانات توضيحية للعرض بس، ومش هتتحفظ عندك.",
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < _pages.length; i++)
                  Container(
                    width: i == _page ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page
                          ? scheme.primary
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                onPressed: () {
                  if (isLast) {
                    widget.onDone();
                  } else {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  }
                },
                child: Text(isLast ? "ابدأ من الصفر" : "التالي"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

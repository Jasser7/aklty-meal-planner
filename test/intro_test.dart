import "package:aklty_meal_planner/main.dart";
import "package:aklty_meal_planner/state/app_state.dart";
import "package:flutter_test/flutter_test.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  testWidgets("أول تشغيل: شاشة مثال، وبعدها بداية فاضية من الصفر",
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const AkltyApp());
    await tester.pumpAndSettle();

    // شاشة المثال ظاهرة وموسومة «مثال» وقابلة للتخطي.
    expect(find.text("مثال"), findsOneWidget);
    expect(find.text("تخطي"), findsOneWidget);

    await tester.tap(find.text("تخطي"));
    await tester.pumpAndSettle();

    // وصلنا للتطبيق نفسه (شاشة الوصفات).
    expect(find.text("الوصفات"), findsWidgets);
    expect(find.text("مثال"), findsNothing);
  });

  test("حالة جديدة: الخطة والمفضلة والمشتريات فاضية", () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppState state = AppState();
    await Future<void>.delayed(Duration.zero);
    expect(state.introSeen, isFalse);
    expect(state.plan, isEmpty);
    expect(state.favorites, isEmpty);
    expect(state.shoppingList, isEmpty);
    expect(state.plannedMealsCount, 0);
  });
}

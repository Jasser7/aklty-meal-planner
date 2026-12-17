import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";

import "screens/favorites_screen.dart";
import "screens/intro_screen.dart";
import "screens/plan_screen.dart";
import "screens/recipes_screen.dart";
import "screens/shopping_screen.dart";
import "state/app_state.dart";
import "theme/app_theme.dart";

void main() {
  runApp(const AkltyApp());
}

/// تطبيق أكلتي: وصفات عربية، خطة وجبات أسبوعية، وقائمة مشتريات تلقائية.
class AkltyApp extends StatefulWidget {
  const AkltyApp({super.key});

  @override
  State<AkltyApp> createState() => _AkltyAppState();
}

class _AkltyAppState extends State<AkltyApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: "أكلتي",
          debugShowCheckedModeBanner: false,
          locale: const Locale("ar"),
          supportedLocales: const <Locale>[Locale("ar"), Locale("en")],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: !_state.loaded
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : _state.introSeen
                  ? HomeShell(state: _state)
                  : IntroScreen(onDone: _state.markIntroSeen),
        );
      },
    );
  }
}

/// الهيكل الرئيسي بأربع شاشات: وصفات، خطة الأسبوع، مشتريات، مفضلة.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const List<String> _titles = <String>[
    "أكلتي",
    "خطة الأسبوع",
    "قائمة المشتريات",
    "المفضلة",
  ];

  @override
  Widget build(BuildContext context) {
    final AppState state = widget.state;
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? child) {
        final List<Widget> screens = <Widget>[
          RecipesScreen(state: state),
          PlanScreen(state: state),
          ShoppingScreen(state: state),
          FavoritesScreen(
            state: state,
            onBrowseRecipes: () => setState(() => _index = 0),
          ),
        ];
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: <Widget>[
              IconButton(
                onPressed: state.toggleDarkMode,
                icon: Icon(state.darkMode ? Icons.light_mode : Icons.dark_mode),
                tooltip: state.darkMode ? "الوضع النهاري" : "الوضع الليلي",
              ),
            ],
          ),
          body: IndexedStack(index: _index, children: screens),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int value) =>
                setState(() => _index = value),
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.restaurant_menu),
                label: "الوصفات",
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month),
                label: "الخطة",
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_basket),
                label: "المشتريات",
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite),
                label: "المفضلة",
              ),
            ],
          ),
        );
      },
    );
  }
}

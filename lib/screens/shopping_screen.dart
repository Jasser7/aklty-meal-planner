import "package:flutter/material.dart";

import "../state/app_state.dart";
import "../state/shopping.dart";

/// قائمة مشتريات بتتولد تلقائيًا من خطة الأسبوع.
class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<ShoppingItem> items = state.shoppingList;
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.shopping_basket_outlined, size: 64),
              SizedBox(height: 16),
              Text(
                "لسه مفيش قائمة مشتريات.\n"
                "خطط وجبات الأسبوع الأول، والمكونات هتتجمع هنا لوحدها.",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final int doneCount = items
        .where((ShoppingItem item) => state.isShoppingChecked(item.name))
        .length;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "جبت $doneCount من ${items.length} حاجة",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LinearProgressIndicator(
            value: items.isEmpty ? 0 : doneCount / items.length,
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) {
              final ShoppingItem item = items[index];
              final bool checked = state.isShoppingChecked(item.name);
              return CheckboxListTile(
                value: checked,
                onChanged: (_) => state.toggleShoppingChecked(item.name),
                title: Text(
                  item.name,
                  style: TextStyle(
                    decoration: checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: item.times > 1
                    ? Text("محتاجينه في ${item.times} وصفات")
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

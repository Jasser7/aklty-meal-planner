import "package:flutter/material.dart";

import "../data/recipes_data.dart";
import "../models/recipe.dart";
import "../state/app_state.dart";
import "../theme/app_theme.dart";
import "recipe_detail_screen.dart";

/// خطة الأسبوع: 7 أيام × فطار/غدا/عشا.
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final int todayIndex = todayPlanIndex();
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  "مخطط ${state.plannedMealsCount} من 21 وجبة",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                onPressed: state.plannedMealsCount == 0
                    ? null
                    : () => _confirmClear(context),
                icon: const Icon(Icons.delete_sweep),
                label: const Text("امسح الخطة"),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed:
                    state.plannedMealsCount >= 21 ? null : state.fillWeek,
                icon: const Icon(Icons.auto_awesome),
                label: const Text("املا الأسبوع"),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: kWeekDays.length,
            itemBuilder: (BuildContext context, int dayIndex) {
              final bool isToday = dayIndex == todayIndex;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: isToday
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: colorScheme.primary,
                          width: 2,
                        ),
                      )
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            kWeekDays[dayIndex],
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (isToday) ...<Widget>[
                            const SizedBox(width: 8),
                            Chip(
                              label: const Text("النهاردة"),
                              visualDensity: VisualDensity.standard,
                              side: BorderSide.none,
                              backgroundColor: colorScheme.primary,
                              labelStyle: TextStyle(
                                color: colorScheme.onPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                height: 1.65,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final String slot in MealSlot.all)
                        _slotTile(context, dayIndex, slot),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _slotTile(BuildContext context, int dayIndex, String slot) {
    final Recipe? recipe = state.plannedRecipe(dayIndex, slot);
    return ListTile(
      dense: true,
      leading: Icon(categoryIcon(MealSlot.categoryFor(slot))),
      title: Text(MealSlot.label(slot)),
      subtitle: Text(recipe?.title ?? "لسه فاضية — دوس عشان تختار"),
      trailing: recipe == null
          ? const Icon(Icons.add_circle_outline)
          : IconButton(
              icon: const Icon(Icons.close),
              tooltip: "شيل الوجبة",
              onPressed: () => state.setPlannedRecipe(dayIndex, slot, null),
            ),
      onTap: () {
        if (recipe != null) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext context) =>
                  RecipeDetailScreen(recipe: recipe, state: state),
            ),
          );
        } else {
          _pickRecipe(context, dayIndex, slot);
        }
      },
    );
  }

  Future<void> _pickRecipe(
    BuildContext context,
    int dayIndex,
    String slot,
  ) async {
    final String preferredCategory = MealSlot.categoryFor(slot);
    final List<Recipe> sorted = List<Recipe>.of(kRecipes)
      ..sort((Recipe a, Recipe b) {
        final bool aPreferred = a.category == preferredCategory;
        final bool bPreferred = b.category == preferredCategory;
        if (aPreferred == bPreferred) return a.title.compareTo(b.title);
        return aPreferred ? -1 : 1;
      });

    final Recipe? picked = await showModalBottomSheet<Recipe>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "اختار ${MealSlot.label(slot)} يوم ${kWeekDays[dayIndex]}",
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              for (final Recipe recipe in sorted)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(recipe.colorValue),
                    child: const Icon(
                      Icons.restaurant,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  title: Text(recipe.title),
                  subtitle: Text(
                    "${recipe.category} • ${recipe.minutes} دقيقة • "
                    "${recipe.calories} سعر",
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(recipe),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    state.setPlannedRecipe(dayIndex, slot, picked.id);
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("تمسح خطة الأسبوع؟"),
          content: const Text(
            "هتتمسح كل الوجبات المخططة وقائمة المشتريات المرتبطة بيها.",
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text("لا، خليها"),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text("أيوه، امسح"),
            ),
          ],
        );
      },
    );
    if (confirmed == true) state.clearPlan();
  }
}

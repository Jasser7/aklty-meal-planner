import "package:flutter/material.dart";

import "../models/recipe.dart";
import "../state/app_state.dart";
import "../widgets/recipe_image.dart";

/// تفاصيل وصفة: مكونات وخطوات، مع إضافة للمفضلة أو لخطة الأسبوع.
class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.state,
  });

  final Recipe recipe;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, Widget? child) {
        final bool favorite = state.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: <Widget>[
              IconButton(
                onPressed: () => state.toggleFavorite(recipe.id),
                icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
                tooltip: favorite ? "شيل من المفضلة" : "ضيف للمفضلة",
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double imageHeight =
                      (constraints.maxWidth * 9 / 16).clamp(180.0, 280.0);
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: RecipeImage(
                      recipe: recipe,
                      height: imageHeight,
                      iconSize: 72,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Chip(
                    avatar: const Icon(Icons.category, size: 18),
                    label: Text(recipe.category),
                  ),
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 18),
                    label: Text("${recipe.minutes} دقيقة"),
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_fire_department, size: 18),
                    label: Text("${recipe.calories} سعر تقريبًا"),
                  ),
                  Chip(
                    avatar: const Icon(Icons.signal_cellular_alt, size: 18),
                    label: Text(recipe.difficulty),
                  ),
                  Chip(
                    avatar: const Icon(Icons.people, size: 18),
                    label: Text("تكفي ${recipe.servings}"),
                  ),
                  for (final String tag in recipe.tags)
                    Chip(
                      avatar: const Icon(Icons.local_offer, size: 18),
                      label: Text(tag),
                    ),
                ],
              ),
              if (recipe.secretTip.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.tips_and_updates,
                        color:
                            Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              "سر الطعم",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(recipe.secretTip),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                "المكونات",
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final Ingredient ingredient in recipe.ingredients)
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.circle,
                    size: 8,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(ingredient.label),
                ),
              const SizedBox(height: 16),
              Text(
                "طريقة التحضير",
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < recipe.steps.length; i++)
                ListTile(
                  leading: CircleAvatar(child: Text("${i + 1}")),
                  title: Text(recipe.steps[i]),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => _addToPlan(context),
                icon: const Icon(Icons.calendar_month),
                label: const Text("ضيفها لخطة الأسبوع"),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _addToPlan(BuildContext context) async {
    final _PlanChoice? choice = await showModalBottomSheet<_PlanChoice>(
      context: context,
      builder: (BuildContext sheetContext) {
        int dayIndex = 0;
        String slot = MealSlot.lunch;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    "تحط «${recipe.title}» إمتى؟",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (int i = 0; i < kWeekDays.length; i++)
                        ChoiceChip(
                          label: Text(kWeekDays[i]),
                          selected: dayIndex == i,
                          onSelected: (_) => setSheetState(() => dayIndex = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final String value in MealSlot.all)
                        ChoiceChip(
                          label: Text(MealSlot.label(value)),
                          selected: slot == value,
                          onSelected: (_) => setSheetState(() => slot = value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(sheetContext)
                        .pop(_PlanChoice(dayIndex: dayIndex, slot: slot)),
                    child: const Text("تمام، ضيفها"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (choice == null || !context.mounted) return;
    state.setPlannedRecipe(choice.dayIndex, choice.slot, recipe.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "اتضافت «${recipe.title}» في ${kWeekDays[choice.dayIndex]} "
          "(${MealSlot.label(choice.slot)})",
        ),
      ),
    );
  }
}

class _PlanChoice {
  const _PlanChoice({required this.dayIndex, required this.slot});

  final int dayIndex;
  final String slot;
}

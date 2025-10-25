import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/meal_plan_provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/grocery_list_provider.dart';
import '../models/meal_plan.dart';
import 'recipe_list_screen.dart';
import 'recipe_detail_screen.dart';

class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => _generateGroceryList(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildWeekSelector(context),
          Expanded(
            child: _buildWeekView(context),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekSelector(BuildContext context) {
    return Consumer<MealPlanProvider>(
      builder: (context, mealPlanProvider, child) {
        final weekStart = mealPlanProvider.selectedWeekStart;
        final weekEnd = weekStart.add(const Duration(days: 6));

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => mealPlanProvider.goToPreviousWeek(),
              ),
              Column(
                children: [
                  Text(
                    'Week of',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d').format(weekEnd)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => mealPlanProvider.goToNextWeek(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeekView(BuildContext context) {
    return Consumer2<MealPlanProvider, RecipeProvider>(
      builder: (context, mealPlanProvider, recipeProvider, child) {
        final weekPlans = mealPlanProvider.getWeekMealPlans();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: weekPlans.length,
          itemBuilder: (context, index) {
            final mealPlan = weekPlans[index];
            return _buildDayCard(context, mealPlan, recipeProvider);
          },
        );
      },
    );
  }

  Widget _buildDayCard(
    BuildContext context,
    MealPlan mealPlan,
    RecipeProvider recipeProvider,
  ) {
    final dayName = DateFormat('EEEE').format(mealPlan.date);
    final dayDate = DateFormat('MMM d').format(mealPlan.date);
    final isToday = DateTime.now().day == mealPlan.date.day &&
        DateTime.now().month == mealPlan.date.month &&
        DateTime.now().year == mealPlan.date.year;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Row(
          children: [
            Text(
              '$dayName, $dayDate',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    color: isToday ? Theme.of(context).primaryColor : null,
                  ),
            ),
            if (isToday) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Today',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        children: [
          ...MealType.values.map((mealType) {
            final recipeId = mealPlan.meals[mealType];
            final recipe = recipeId != null
                ? recipeProvider.getRecipeById(recipeId)
                : null;

            return _buildMealSlot(
              context,
              mealPlan.date,
              mealType,
              recipe,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMealSlot(
    BuildContext context,
    DateTime date,
    MealType mealType,
    dynamic recipe,
  ) {
    return ListTile(
      leading: Text(
        mealType.icon,
        style: const TextStyle(fontSize: 24),
      ),
      title: Text(mealType.displayName),
      subtitle: recipe != null
          ? Text(recipe.name)
          : const Text('No meal planned'),
      trailing: recipe != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.visibility),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecipeDetailScreen(recipe: recipe),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () async {
                    final mealPlanProvider = Provider.of<MealPlanProvider>(
                      context,
                      listen: false,
                    );
                    await mealPlanProvider.removeMeal(date, mealType);
                  },
                ),
              ],
            )
          : IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _showAddMealDialog(context, date, mealType),
            ),
    );
  }

  void _showAddMealDialog(
    BuildContext context,
    DateTime date,
    MealType mealType,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Add ${mealType.displayName}'),
          content: const Text('Choose a recipe from the list'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RecipeListScreen(),
                  ),
                );
              },
              child: const Text('Browse Recipes'),
            ),
          ],
        );
      },
    );
  }

  void _generateGroceryList(BuildContext context) async {
    final mealPlanProvider = Provider.of<MealPlanProvider>(
      context,
      listen: false,
    );
    final recipeProvider = Provider.of<RecipeProvider>(
      context,
      listen: false,
    );
    final groceryProvider = Provider.of<GroceryListProvider>(
      context,
      listen: false,
    );

    final recipeIds = mealPlanProvider.getAllRecipeIdsForWeek();
    final recipes = recipeProvider.getRecipesByIds(recipeIds);

    if (recipes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No meals planned for this week'),
        ),
      );
      return;
    }

    await groceryProvider.generateFromRecipes(recipes);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated grocery list with ${groceryProvider.totalItems} items'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () {
              // Navigate to grocery list
            },
          ),
        ),
      );
    }
  }
}

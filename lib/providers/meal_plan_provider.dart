import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/meal_plan.dart';
import '../services/database_helper.dart';

class MealPlanProvider with ChangeNotifier {
  Map<String, MealPlan> _mealPlans = {}; // Key: date string (yyyy-MM-dd)
  DateTime _selectedWeekStart = DateTime.now();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  MealPlanProvider() {
    _selectedWeekStart = _getWeekStart(DateTime.now());
    loadMealPlans();
  }

  Map<String, MealPlan> get mealPlans => _mealPlans;
  DateTime get selectedWeekStart => _selectedWeekStart;

  DateTime _getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return date.subtract(Duration(days: weekday - 1));
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> loadMealPlans() async {
    final weekEnd = _selectedWeekStart.add(const Duration(days: 6));
    final plans = await _dbHelper.getMealPlans(_selectedWeekStart, weekEnd);

    _mealPlans.clear();
    for (var plan in plans) {
      _mealPlans[_getDateKey(plan.date)] = plan;
    }

    notifyListeners();
  }

  List<MealPlan> getWeekMealPlans() {
    List<MealPlan> weekPlans = [];
    for (int i = 0; i < 7; i++) {
      final date = _selectedWeekStart.add(Duration(days: i));
      final dateKey = _getDateKey(date);
      weekPlans.add(
        _mealPlans[dateKey] ??
            MealPlan(
              id: _uuid.v4(),
              date: date,
            ),
      );
    }
    return weekPlans;
  }

  MealPlan getMealPlanForDate(DateTime date) {
    final dateKey = _getDateKey(date);
    return _mealPlans[dateKey] ??
        MealPlan(
          id: _uuid.v4(),
          date: date,
        );
  }

  Future<void> setMeal(DateTime date, MealType mealType, String? recipeId) async {
    final dateKey = _getDateKey(date);
    MealPlan plan = _mealPlans[dateKey] ??
        MealPlan(
          id: _uuid.v4(),
          date: date,
        );

    final updatedMeals = Map<MealType, String?>.from(plan.meals);
    updatedMeals[mealType] = recipeId;

    plan = plan.copyWith(meals: updatedMeals);
    _mealPlans[dateKey] = plan;

    await _dbHelper.saveMealPlan(plan);
    notifyListeners();
  }

  Future<void> removeMeal(DateTime date, MealType mealType) async {
    await setMeal(date, mealType, null);
  }

  Future<void> clearMealPlan(DateTime date) async {
    final dateKey = _getDateKey(date);
    final plan = _mealPlans[dateKey];

    if (plan != null) {
      await _dbHelper.deleteMealPlan(plan.id);
      _mealPlans.remove(dateKey);
      notifyListeners();
    }
  }

  void goToNextWeek() {
    _selectedWeekStart = _selectedWeekStart.add(const Duration(days: 7));
    loadMealPlans();
  }

  void goToPreviousWeek() {
    _selectedWeekStart = _selectedWeekStart.subtract(const Duration(days: 7));
    loadMealPlans();
  }

  void goToCurrentWeek() {
    _selectedWeekStart = _getWeekStart(DateTime.now());
    loadMealPlans();
  }

  List<String> getAllRecipeIdsForWeek() {
    List<String> recipeIds = [];
    final weekPlans = getWeekMealPlans();

    for (var plan in weekPlans) {
      for (var recipeId in plan.meals.values) {
        if (recipeId != null && !recipeIds.contains(recipeId)) {
          recipeIds.add(recipeId);
        }
      }
    }

    return recipeIds;
  }
}

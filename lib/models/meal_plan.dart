class MealPlan {
  final String id;
  final DateTime date;
  final Map<MealType, String?> meals; // Maps meal type to recipe ID

  MealPlan({
    required this.id,
    required this.date,
    Map<MealType, String?>? meals,
  }) : meals = meals ??
            {
              MealType.breakfast: null,
              MealType.lunch: null,
              MealType.dinner: null,
              MealType.snack: null,
            };

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'breakfast': meals[MealType.breakfast],
      'lunch': meals[MealType.lunch],
      'dinner': meals[MealType.dinner],
      'snack': meals[MealType.snack],
    };
  }

  factory MealPlan.fromMap(Map<String, dynamic> map) {
    return MealPlan(
      id: map['id'],
      date: DateTime.parse(map['date']),
      meals: {
        MealType.breakfast: map['breakfast'],
        MealType.lunch: map['lunch'],
        MealType.dinner: map['dinner'],
        MealType.snack: map['snack'],
      },
    );
  }

  MealPlan copyWith({
    String? id,
    DateTime? date,
    Map<MealType, String?>? meals,
  }) {
    return MealPlan(
      id: id ?? this.id,
      date: date ?? this.date,
      meals: meals ?? Map.from(this.meals),
    );
  }

  bool hasAnyMeal() {
    return meals.values.any((recipeId) => recipeId != null);
  }
}

enum MealType {
  breakfast,
  lunch,
  dinner,
  snack,
}

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get icon {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '🌞';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍎';
    }
  }
}

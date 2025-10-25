class Recipe {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTime; // in minutes
  final int cookTime; // in minutes
  final int servings;
  final DietaryCategory category;
  final Difficulty difficulty;
  final Nutrition nutrition;
  final double rating;
  final int reviewCount;
  bool isFavorite;

  Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.category,
    required this.difficulty,
    required this.nutrition,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFavorite = false,
  });

  int get totalTime => prepTime + cookTime;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'ingredients': ingredients.join('|'),
      'instructions': instructions.join('|'),
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'category': category.toString(),
      'difficulty': difficulty.toString(),
      'calories': nutrition.calories,
      'protein': nutrition.protein,
      'carbs': nutrition.carbs,
      'fat': nutrition.fat,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory Recipe.fromMap(Map<String, dynamic> map) {
    return Recipe(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      imageUrl: map['imageUrl'],
      ingredients: (map['ingredients'] as String).split('|'),
      instructions: (map['instructions'] as String).split('|'),
      prepTime: map['prepTime'],
      cookTime: map['cookTime'],
      servings: map['servings'],
      category: DietaryCategory.values.firstWhere(
        (e) => e.toString() == map['category'],
      ),
      difficulty: Difficulty.values.firstWhere(
        (e) => e.toString() == map['difficulty'],
      ),
      nutrition: Nutrition(
        calories: map['calories'],
        protein: map['protein'],
        carbs: map['carbs'],
        fat: map['fat'],
      ),
      rating: map['rating'],
      reviewCount: map['reviewCount'],
      isFavorite: map['isFavorite'] == 1,
    );
  }

  Recipe copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    List<String>? ingredients,
    List<String>? instructions,
    int? prepTime,
    int? cookTime,
    int? servings,
    DietaryCategory? category,
    Difficulty? difficulty,
    Nutrition? nutrition,
    double? rating,
    int? reviewCount,
    bool? isFavorite,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      prepTime: prepTime ?? this.prepTime,
      cookTime: cookTime ?? this.cookTime,
      servings: servings ?? this.servings,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      nutrition: nutrition ?? this.nutrition,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}

enum DietaryCategory {
  carnivore,
  vegan,
  glutenFree,
  all,
}

extension DietaryCategoryExtension on DietaryCategory {
  String get displayName {
    switch (this) {
      case DietaryCategory.carnivore:
        return 'Carnivore';
      case DietaryCategory.vegan:
        return 'Vegan';
      case DietaryCategory.glutenFree:
        return 'Gluten-Free';
      case DietaryCategory.all:
        return 'All';
    }
  }
}

enum Difficulty {
  easy,
  medium,
  hard,
}

extension DifficultyExtension on Difficulty {
  String get displayName {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

class Nutrition {
  final int calories;
  final int protein; // grams
  final int carbs; // grams
  final int fat; // grams

  Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

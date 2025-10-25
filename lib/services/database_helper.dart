import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/recipe.dart';
import '../models/meal_plan.dart';
import '../models/grocery_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('balanced_bite.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Recipes table
    await db.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        ingredients TEXT NOT NULL,
        instructions TEXT NOT NULL,
        prepTime INTEGER NOT NULL,
        cookTime INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        category TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein INTEGER NOT NULL,
        carbs INTEGER NOT NULL,
        fat INTEGER NOT NULL,
        rating REAL NOT NULL,
        reviewCount INTEGER NOT NULL,
        isFavorite INTEGER NOT NULL
      )
    ''');

    // Favorites table
    await db.execute('''
      CREATE TABLE favorites (
        id TEXT PRIMARY KEY,
        recipeId TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Meal Plans table
    await db.execute('''
      CREATE TABLE meal_plans (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        breakfast TEXT,
        lunch TEXT,
        dinner TEXT,
        snack TEXT
      )
    ''');

    // Grocery List table
    await db.execute('''
      CREATE TABLE grocery_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity TEXT NOT NULL,
        category TEXT NOT NULL,
        isChecked INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add recipes table for version 2
      await db.execute('''
        CREATE TABLE recipes (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT NOT NULL,
          imageUrl TEXT NOT NULL,
          ingredients TEXT NOT NULL,
          instructions TEXT NOT NULL,
          prepTime INTEGER NOT NULL,
          cookTime INTEGER NOT NULL,
          servings INTEGER NOT NULL,
          category TEXT NOT NULL,
          difficulty TEXT NOT NULL,
          calories INTEGER NOT NULL,
          protein INTEGER NOT NULL,
          carbs INTEGER NOT NULL,
          fat INTEGER NOT NULL,
          rating REAL NOT NULL,
          reviewCount INTEGER NOT NULL,
          isFavorite INTEGER NOT NULL
        )
      ''');
    }
  }

  // Recipe operations
  Future<void> insertRecipe(Recipe recipe) async {
    final db = await database;
    await db.insert(
      'recipes',
      recipe.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertRecipes(List<Recipe> recipes) async {
    final db = await database;
    final batch = db.batch();
    for (var recipe in recipes) {
      batch.insert(
        'recipes',
        recipe.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<Recipe?> getRecipe(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Recipe.fromMap(maps.first);
  }

  Future<List<Recipe>> getAllRecipes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('recipes');
    return maps.map((map) => Recipe.fromMap(map)).toList();
  }

  Future<List<Recipe>> getRecipesByCategory(DietaryCategory category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'category = ?',
      whereArgs: [category.toString()],
    );
    return maps.map((map) => Recipe.fromMap(map)).toList();
  }

  Future<List<Recipe>> getFavoriteRecipes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'isFavorite = ?',
      whereArgs: [1],
    );
    return maps.map((map) => Recipe.fromMap(map)).toList();
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final db = await database;
    await db.update(
      'recipes',
      recipe.toMap(),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  Future<void> deleteRecipe(String id) async {
    final db = await database;
    await db.delete(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllRecipes() async {
    final db = await database;
    await db.delete('recipes');
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'name LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((map) => Recipe.fromMap(map)).toList();
  }

  // Favorites operations
  Future<void> addFavorite(String recipeId) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'recipeId': recipeId,
        'createdAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(String recipeId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'recipeId = ?',
      whereArgs: [recipeId],
    );
  }

  Future<List<String>> getFavoriteRecipeIds() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('favorites');
    return maps.map((map) => map['recipeId'] as String).toList();
  }

  Future<bool> isFavorite(String recipeId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'favorites',
      where: 'recipeId = ?',
      whereArgs: [recipeId],
    );
    return maps.isNotEmpty;
  }

  // Meal Plans operations
  Future<void> saveMealPlan(MealPlan mealPlan) async {
    final db = await database;
    await db.insert(
      'meal_plans',
      mealPlan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMealPlan(String id) async {
    final db = await database;
    await db.delete(
      'meal_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<MealPlan>> getMealPlans(DateTime startDate, DateTime endDate) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meal_plans',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
    );
    return maps.map((map) => MealPlan.fromMap(map)).toList();
  }

  Future<MealPlan?> getMealPlanByDate(DateTime date) async {
    final db = await database;
    final dateString = DateTime(date.year, date.month, date.day).toIso8601String();
    final List<Map<String, dynamic>> maps = await db.query(
      'meal_plans',
      where: 'date = ?',
      whereArgs: [dateString],
    );
    if (maps.isEmpty) return null;
    return MealPlan.fromMap(maps.first);
  }

  // Grocery List operations
  Future<void> addGroceryItem(GroceryItem item) async {
    final db = await database;
    await db.insert(
      'grocery_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateGroceryItem(GroceryItem item) async {
    final db = await database;
    await db.update(
      'grocery_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteGroceryItem(String id) async {
    final db = await database;
    await db.delete(
      'grocery_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearGroceryList() async {
    final db = await database;
    await db.delete('grocery_items');
  }

  Future<List<GroceryItem>> getGroceryItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('grocery_items');
    return maps.map((map) => GroceryItem.fromMap(map)).toList();
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

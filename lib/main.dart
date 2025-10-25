// BalancedBite - Recipe & Meal Planning App
// Single File Version with SQLite Database Support

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Web-specific imports
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database factory for web
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
    print('🌐 Web database factory initialized');
  }

  runApp(const BalancedBiteApp());
}

class Recipe {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTime;
  final int cookTime;
  final int servings;
  final String category; // 'carnivore', 'vegan', 'glutenFree'
  final String difficulty; // 'easy', 'medium', 'hard'
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final double rating;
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
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.rating = 0.0,
    this.isFavorite = false,
  });

  int get totalTime => prepTime + cookTime;
}

// ============================================================================
// DATABASE HELPER
// ============================================================================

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
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      print('📊 Database path: $path');

      final db = await openDatabase(
        path,
        version: 2, // Updated to match database_schema.sql with indexes
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );

      print('✅ Database opened successfully (v2)');
      return db;
    } catch (e) {
      print('❌ Database initialization error: $e');
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    print('📋 Creating database schema from database_schema.sql...');

    // FAVORITES TABLE - matches database_schema.sql
    await db.execute('''
      CREATE TABLE favorites (
        id TEXT PRIMARY KEY,
        recipeId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        UNIQUE(recipeId)
      )
    ''');
    print('✅ Created table: favorites');

    // Create index for faster lookups by recipe ID
    await db.execute('''
      CREATE INDEX idx_favorites_recipeId ON favorites(recipeId)
    ''');
    print('✅ Created index: idx_favorites_recipeId');

    // MEAL PLANS TABLE - matches database_schema.sql
    await db.execute('''
      CREATE TABLE meal_plans (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL UNIQUE,
        breakfast TEXT,
        lunch TEXT,
        dinner TEXT,
        snack TEXT
      )
    ''');
    print('✅ Created table: meal_plans');

    // Create index for faster date-based queries
    await db.execute('''
      CREATE INDEX idx_meal_plans_date ON meal_plans(date)
    ''');
    print('✅ Created index: idx_meal_plans_date');

    // GROCERY ITEMS TABLE - matches database_schema.sql
    await db.execute('''
      CREATE TABLE grocery_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        isChecked INTEGER NOT NULL DEFAULT 0,
        CHECK(isChecked IN (0, 1))
      )
    ''');
    print('✅ Created table: grocery_items');

    // Create index for faster queries on checked status
    await db.execute('''
      CREATE INDEX idx_grocery_items_checked ON grocery_items(isChecked)
    ''');
    print('✅ Created index: idx_grocery_items_checked');

    print('🎉 Database schema created successfully!');
    print('📄 Schema matches: database_schema.sql');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    print('🔄 Upgrading database from v$oldVersion to v$newVersion...');

    if (oldVersion < 2) {
      // Add indexes that were missing in version 1
      print('📋 Adding indexes to existing tables...');

      try {
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_favorites_recipeId ON favorites(recipeId)
        ''');
        print('✅ Added index: idx_favorites_recipeId');
      } catch (e) {
        print('ℹ️  Index idx_favorites_recipeId may already exist');
      }

      try {
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_meal_plans_date ON meal_plans(date)
        ''');
        print('✅ Added index: idx_meal_plans_date');
      } catch (e) {
        print('ℹ️  Index idx_meal_plans_date may already exist');
      }

      try {
        await db.execute('''
          CREATE INDEX IF NOT EXISTS idx_grocery_items_checked ON grocery_items(isChecked)
        ''');
        print('✅ Added index: idx_grocery_items_checked');
      } catch (e) {
        print('ℹ️  Index idx_grocery_items_checked may already exist');
      }

      print('✅ Upgrade to v2 complete!');
    }
  }

  // Favorites
  Future<void> addFavorite(String recipeId) async {
    final db = await database;
    await db.insert('favorites', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'recipeId': recipeId,
      'createdAt': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeFavorite(String recipeId) async {
    final db = await database;
    await db.delete('favorites', where: 'recipeId = ?', whereArgs: [recipeId]);
  }

  Future<List<String>> getFavoriteRecipeIds() async {
    final db = await database;
    final maps = await db.query('favorites');
    return maps.map((map) => map['recipeId'] as String).toList();
  }

  // Meal Plans
  Future<void> saveMealPlan(String date, Map<String, String?> meals) async {
    final db = await database;
    await db.insert('meal_plans', {
      'id': date,
      'date': date,
      'breakfast': meals['breakfast'],
      'lunch': meals['lunch'],
      'dinner': meals['dinner'],
      'snack': meals['snack'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Map<String, String?>>> getAllMealPlans() async {
    final db = await database;
    final maps = await db.query('meal_plans');

    Map<String, Map<String, String?>> mealPlans = {};
    for (var map in maps) {
      mealPlans[map['date'] as String] = {
        'breakfast': map['breakfast'] as String?,
        'lunch': map['lunch'] as String?,
        'dinner': map['dinner'] as String?,
        'snack': map['snack'] as String?,
      };
    }
    return mealPlans;
  }

  // Grocery Items
  Future<void> addGroceryItem(GroceryItem item) async {
    final db = await database;
    await db.insert('grocery_items', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'name': item.name,
      'isChecked': item.isChecked ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateGroceryItem(String id, bool isChecked) async {
    final db = await database;
    await db.update(
      'grocery_items',
      {'isChecked': isChecked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteGroceryItem(String id) async {
    final db = await database;
    await db.delete('grocery_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GroceryItem>> getGroceryItems() async {
    final db = await database;
    final maps = await db.query('grocery_items');
    return maps
        .map(
          (map) => GroceryItem(
            name: map['name'] as String,
            isChecked: map['isChecked'] == 1,
          ),
        )
        .toList();
  }

  Future<void> clearGroceryList() async {
    final db = await database;
    await db.delete('grocery_items');
  }
}

// ============================================================================
// SAMPLE DATA
// ============================================================================

class SampleData {
  static List<Recipe> recipes = [
    Recipe(
      id: '1',
      name: 'Grilled Salmon Bowl',
      description: 'Perfectly grilled salmon with quinoa and fresh vegetables',
      imageUrl:
          'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=800',
      ingredients: [
        '2 salmon fillets',
        '1 cup quinoa',
        '2 cups spinach',
        '1 avocado',
        'Olive oil',
        'Lemon',
        'Salt and pepper',
      ],
      instructions: [
        'Preheat grill to 400°F',
        'Season salmon',
        'Cook quinoa',
        'Grill salmon 4-5 min per side',
        'Sauté spinach',
        'Assemble bowl',
        'Serve',
      ],
      prepTime: 15,
      cookTime: 20,
      servings: 2,
      category: 'carnivore',
      difficulty: 'medium',
      calories: 520,
      protein: 35,
      carbs: 42,
      fat: 22,
      rating: 4.8,
    ),
    Recipe(
      id: '2',
      name: 'Quinoa Buddha Bowl',
      description: 'Colorful vegan bowl packed with nutrients',
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
      ingredients: [
        '1 cup quinoa',
        '1 can chickpeas',
        '2 cups kale',
        '1 sweet potato',
        '1 avocado',
        'Tahini',
        'Lemon juice',
      ],
      instructions: [
        'Cook quinoa',
        'Roast sweet potato at 400°F',
        'Roast chickpeas',
        'Massage kale',
        'Make tahini dressing',
        'Assemble bowl',
      ],
      prepTime: 15,
      cookTime: 30,
      servings: 2,
      category: 'vegan',
      difficulty: 'easy',
      calories: 480,
      protein: 16,
      carbs: 62,
      fat: 18,
      rating: 4.6,
    ),
    Recipe(
      id: '3',
      name: 'Chicken Stir-Fry',
      description: 'Quick and healthy chicken stir-fry',
      imageUrl:
          'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?w=800',
      ingredients: [
        '1 lb chicken breast',
        '2 cups broccoli',
        'Bell peppers',
        'Soy sauce',
        'Sesame oil',
        'Garlic',
        'Ginger',
      ],
      instructions: [
        'Slice chicken',
        'Heat wok',
        'Stir-fry chicken',
        'Add vegetables',
        'Add sauce',
        'Serve over rice',
      ],
      prepTime: 15,
      cookTime: 15,
      servings: 4,
      category: 'carnivore',
      difficulty: 'easy',
      calories: 380,
      protein: 32,
      carbs: 38,
      fat: 12,
      rating: 4.7,
    ),
    Recipe(
      id: '4',
      name: 'Cauliflower Pizza',
      description: 'Gluten-free pizza with cauliflower crust',
      imageUrl:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
      ingredients: [
        '1 cauliflower head',
        '2 eggs',
        '1 cup mozzarella',
        'Pizza sauce',
        'Toppings',
      ],
      instructions: [
        'Rice cauliflower',
        'Microwave 8 min',
        'Mix with eggs and cheese',
        'Bake crust 20 min',
        'Add toppings',
        'Bake 10 more min',
      ],
      prepTime: 20,
      cookTime: 30,
      servings: 4,
      category: 'glutenFree',
      difficulty: 'medium',
      calories: 280,
      protein: 20,
      carbs: 18,
      fat: 16,
      rating: 4.5,
    ),
    Recipe(
      id: '5',
      name: 'Vegan Pad Thai',
      description: 'Classic Thai noodles with tofu',
      imageUrl:
          'https://images.unsplash.com/photo-1559314809-0d155014e29e?w=800',
      ingredients: [
        '8 oz rice noodles',
        '1 block tofu',
        'Bean sprouts',
        'Peanuts',
        'Soy sauce',
        'Tamarind',
        'Lime',
      ],
      instructions: [
        'Cook noodles',
        'Fry tofu',
        'Make sauce',
        'Combine all',
        'Top with peanuts',
      ],
      prepTime: 20,
      cookTime: 15,
      servings: 4,
      category: 'vegan',
      difficulty: 'medium',
      calories: 420,
      protein: 18,
      carbs: 58,
      fat: 14,
      rating: 4.8,
    ),
  ];
}

// ============================================================================
// APP STATE
// ============================================================================

class AppState extends ChangeNotifier {
  // Recipes
  List<Recipe> _recipes = SampleData.recipes;
  List<Recipe> _filteredRecipes = SampleData.recipes;
  String _categoryFilter = 'all';
  String _searchQuery = '';

  // Meal Plan
  Map<String, Map<String, String?>> _mealPlan =
      {}; // date -> {breakfast, lunch, dinner, snack}

  // Grocery List
  List<GroceryItem> _groceryItems = [];

  // Theme
  ThemeMode _themeMode = ThemeMode.system;

  // Database
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  AppState() {
    _loadFromDatabase();
  }

  Future<void> _loadFromDatabase() async {
    try {
      print('🔄 Loading data from database...');

      // Load favorites
      final favoriteIds = await _dbHelper.getFavoriteRecipeIds();
      print('📚 Loaded ${favoriteIds.length} favorites from database');
      for (var recipe in _recipes) {
        recipe.isFavorite = favoriteIds.contains(recipe.id);
      }

      // Load meal plans
      _mealPlan = await _dbHelper.getAllMealPlans();
      print('📅 Loaded ${_mealPlan.length} meal plans from database');

      // Load grocery list
      _groceryItems = await _dbHelper.getGroceryItems();
      print('🛒 Loaded ${_groceryItems.length} grocery items from database');

      _applyFilters();
      notifyListeners();

      print('✅ Data loaded successfully!');
    } catch (e) {
      print('❌ Error loading from database: $e');
    }
  }

  // Getters
  List<Recipe> get recipes => _filteredRecipes;
  List<Recipe> get favoriteRecipes =>
      _recipes.where((r) => r.isFavorite).toList();
  Map<String, Map<String, String?>> get mealPlan => _mealPlan;
  List<GroceryItem> get groceryItems => _groceryItems;
  ThemeMode get themeMode => _themeMode;

  // Recipe Methods
  void setCategory(String category) {
    _categoryFilter = category;
    _applyFilters();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredRecipes = _recipes.where((recipe) {
      bool matchesCategory =
          _categoryFilter == 'all' || recipe.category == _categoryFilter;
      bool matchesSearch =
          _searchQuery.isEmpty ||
          recipe.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
    notifyListeners();
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    recipe.isFavorite = !recipe.isFavorite;

    if (recipe.isFavorite) {
      print('❤️ Adding favorite: ${recipe.name} (${recipe.id})');
      await _dbHelper.addFavorite(recipe.id);
      print('✅ Favorite saved to database');
    } else {
      print('💔 Removing favorite: ${recipe.name} (${recipe.id})');
      await _dbHelper.removeFavorite(recipe.id);
      print('✅ Favorite removed from database');
    }

    notifyListeners();
  }

  Recipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  // Meal Plan Methods
  Future<void> setMeal(String date, String mealType, String? recipeId) async {
    if (!_mealPlan.containsKey(date)) {
      _mealPlan[date] = {
        'breakfast': null,
        'lunch': null,
        'dinner': null,
        'snack': null,
      };
    }
    _mealPlan[date]![mealType] = recipeId;

    await _dbHelper.saveMealPlan(date, _mealPlan[date]!);
    notifyListeners();
  }

  Map<String, String?> getMealsForDate(String date) {
    return _mealPlan[date] ??
        {'breakfast': null, 'lunch': null, 'dinner': null, 'snack': null};
  }

  // Grocery Methods
  Future<void> generateGroceryList() async {
    await _dbHelper.clearGroceryList();
    _groceryItems.clear();
    Set<String> allIngredients = {};

    _mealPlan.forEach((date, meals) {
      meals.values.where((id) => id != null).forEach((recipeId) {
        Recipe? recipe = getRecipeById(recipeId!);
        if (recipe != null) {
          allIngredients.addAll(recipe.ingredients);
        }
      });
    });

    for (String ingredient in allIngredients) {
      final item = GroceryItem(name: ingredient, isChecked: false);
      _groceryItems.add(item);
      await _dbHelper.addGroceryItem(item);
    }
    notifyListeners();
  }

  Future<void> toggleGroceryItem(int index) async {
    _groceryItems[index].isChecked = !_groceryItems[index].isChecked;

    // Note: For simplicity, we'll reload from database
    // In production, you'd want to store and update item IDs individually
    await _loadFromDatabase();
    notifyListeners();
  }

  Future<void> addGroceryItem(String name) async {
    final item = GroceryItem(name: name, isChecked: false);
    _groceryItems.add(item);
    await _dbHelper.addGroceryItem(item);
    notifyListeners();
  }

  Future<void> removeGroceryItem(int index) async {
    // Note: This is simplified - in production you'd track item IDs
    _groceryItems.removeAt(index);
    await _loadFromDatabase(); // Reload from database
    notifyListeners();
  }

  // Theme Methods
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}

class GroceryItem {
  String name;
  bool isChecked;

  GroceryItem({required this.name, required this.isChecked});
}

// ============================================================================
// MAIN APP
// ============================================================================

class BalancedBiteApp extends StatelessWidget {
  const BalancedBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: () => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'BalancedBite',
            debugShowCheckedModeBanner: false,
            theme: _buildLightTheme(),
            darkTheme: _buildDarkTheme(),
            themeMode: appState.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: const Color(0xFF4CAF50),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF4CAF50),
        secondary: Color(0xFFFF9800),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF212121),
        elevation: 0,
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF81C784),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF81C784),
        secondary: Color(0xFFFF9800),
      ),
    );
  }
}

// ============================================================================
// PROVIDER WIDGET
// ============================================================================

class ChangeNotifierProvider<T extends ChangeNotifier> extends StatefulWidget {
  final T Function() create;
  final Widget child;

  const ChangeNotifierProvider({
    super.key,
    required this.create,
    required this.child,
  });

  @override
  State<ChangeNotifierProvider<T>> createState() =>
      _ChangeNotifierProviderState<T>();

  static T of<T extends ChangeNotifier>(BuildContext context) {
    final provider = context
        .dependOnInheritedWidgetOfExactType<_InheritedProvider<T>>();
    if (provider == null) {
      throw Exception('No provider of type $T found in context');
    }
    return provider.notifier;
  }
}

class _ChangeNotifierProviderState<T extends ChangeNotifier>
    extends State<ChangeNotifierProvider<T>> {
  late T notifier;

  @override
  void initState() {
    super.initState();
    notifier = widget.create();
  }

  @override
  void dispose() {
    notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedProvider<T>(value: notifier, child: widget.child);
  }
}

class _InheritedProvider<T extends ChangeNotifier>
    extends InheritedNotifier<T> {
  final T value;

  const _InheritedProvider({required this.value, required super.child})
    : super(notifier: value);

  @override
  T get notifier => value;
}

class Consumer<T extends ChangeNotifier> extends StatelessWidget {
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;

  const Consumer({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context) {
    final notifier = ChangeNotifierProvider.of<T>(context);
    return builder(context, notifier, child);
  }
}

// ============================================================================
// SCREENS
// ============================================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BalancedBite')),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final recipes = appState.recipes;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Featured Recipe
                if (recipes.isNotEmpty)
                  _buildFeaturedRecipe(context, recipes.first),
                const SizedBox(height: 24),

                // Quick Actions
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          Icons.calendar_today,
                          'Plan',
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MealPlannerScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          Icons.shopping_cart,
                          'Shop',
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const GroceryListScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickAction(
                          context,
                          Icons.favorite,
                          'Favorites',
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const FavoritesScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Categories
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      _buildCategoryChip(context, 'All', 'all'),
                      _buildCategoryChip(context, 'Carnivore', 'carnivore'),
                      _buildCategoryChip(context, 'Vegan', 'vegan'),
                      _buildCategoryChip(context, 'Gluten-Free', 'glutenFree'),
                    ],
                  ),
                ),

                // Recipe List
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'All Recipes',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                ...recipes.map((recipe) => _buildRecipeCard(context, recipe)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedRecipe(BuildContext context, Recipe recipe) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
      ),
      child: Card(
        margin: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.network(
              recipe.imageUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 200,
                color: Colors.grey[300],
                child: const Icon(Icons.restaurant, size: 64),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text('${recipe.totalTime}min • ${recipe.difficulty}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Theme.of(context).primaryColor),
              const SizedBox(height: 8),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String label,
    String category,
  ) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return FilterChip(
          label: Text(label),
          selected: false,
          onSelected: (_) {
            appState.setCategory(category);
          },
        );
      },
    );
  }

  Widget _buildRecipeCard(BuildContext context, Recipe recipe) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Image.network(
          recipe.imageUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(width: 60, height: 60, color: Colors.grey[300]),
        ),
        title: Text(recipe.name),
        subtitle: Text('${recipe.totalTime}min • ${recipe.difficulty}'),
        trailing: Consumer<AppState>(
          builder: (context, appState, _) {
            return IconButton(
              icon: Icon(
                recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: recipe.isFavorite ? Colors.red : null,
              ),
              onPressed: () async {
                await appState.toggleFavorite(recipe);
              },
            );
          },
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          Consumer<AppState>(
            builder: (context, appState, _) {
              return IconButton(
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: recipe.isFavorite ? Colors.red : null,
                ),
                onPressed: () async {
                  await appState.toggleFavorite(recipe);
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              recipe.imageUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(height: 250, color: Colors.grey[300]),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(recipe.description),
                  const SizedBox(height: 16),
                  Text(
                    '⏱️ ${recipe.totalTime}min • 👥 ${recipe.servings} servings • 📊 ${recipe.difficulty}',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Ingredients',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  ...recipe.ingredients.map(
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('• $i'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Instructions',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  ...recipe.instructions.asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('${e.key + 1}. ${e.value}'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Nutrition',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Calories: ${recipe.calories} • Protein: ${recipe.protein}g • Carbs: ${recipe.carbs}g • Fat: ${recipe.fat}g',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MealPlannerScreen extends StatelessWidget {
  const MealPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekDays = List.generate(7, (i) => now.add(Duration(days: i)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () async {
              final appState = ChangeNotifierProvider.of<AppState>(context);
              await appState.generateGroceryList();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Grocery list generated!')),
                );
              }
            },
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return ListView.builder(
            itemCount: weekDays.length,
            itemBuilder: (context, index) {
              final date = weekDays[index];
              final dateKey = '${date.year}-${date.month}-${date.day}';
              final meals = appState.getMealsForDate(dateKey);

              return Card(
                margin: const EdgeInsets.all(8),
                child: ExpansionTile(
                  title: Text(
                    '${_getDayName(date.weekday)} ${date.month}/${date.day}',
                  ),
                  children: [
                    _buildMealSlot(
                      context,
                      dateKey,
                      'breakfast',
                      '🌅 Breakfast',
                      meals['breakfast'],
                    ),
                    _buildMealSlot(
                      context,
                      dateKey,
                      'lunch',
                      '🌞 Lunch',
                      meals['lunch'],
                    ),
                    _buildMealSlot(
                      context,
                      dateKey,
                      'dinner',
                      '🌙 Dinner',
                      meals['dinner'],
                    ),
                    _buildMealSlot(
                      context,
                      dateKey,
                      'snack',
                      '🍎 Snack',
                      meals['snack'],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  Widget _buildMealSlot(
    BuildContext context,
    String date,
    String mealType,
    String label,
    String? recipeId,
  ) {
    final appState = ChangeNotifierProvider.of<AppState>(context);
    final recipe = recipeId != null ? appState.getRecipeById(recipeId) : null;

    return ListTile(
      title: Text(label),
      subtitle: Text(recipe?.name ?? 'No meal planned'),
      trailing: IconButton(
        icon: Icon(recipe != null ? Icons.close : Icons.add),
        onPressed: () async {
          if (recipe != null) {
            await appState.setMeal(date, mealType, null);
          } else {
            _showRecipePicker(context, date, mealType);
          }
        },
      ),
    );
  }

  void _showRecipePicker(BuildContext context, String date, String mealType) {
    final appState = ChangeNotifierProvider.of<AppState>(context);
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: appState.recipes.length,
          itemBuilder: (context, index) {
            final recipe = appState.recipes[index];
            return ListTile(
              leading: Image.network(
                recipe.imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Container(width: 50, height: 50, color: Colors.grey[300]),
              ),
              title: Text(recipe.name),
              onTap: () async {
                Navigator.pop(context); // Pop first to avoid async gap
                await appState.setMeal(date, mealType, recipe.id);
              },
            );
          },
        );
      },
    );
  }
}

class GroceryListScreen extends StatelessWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grocery List')),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          if (appState.groceryItems.isEmpty) {
            return const Center(
              child: Text('No items yet. Generate from meal plan!'),
            );
          }

          return ListView.builder(
            itemCount: appState.groceryItems.length,
            itemBuilder: (context, index) {
              final item = appState.groceryItems[index];
              return CheckboxListTile(
                title: Text(
                  item.name,
                  style: TextStyle(
                    decoration: item.isChecked
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                value: item.isChecked,
                onChanged: (_) async {
                  await appState.toggleGroceryItem(index);
                },
                secondary: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    await appState.removeGroceryItem(index);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Item'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Item name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final appState = ChangeNotifierProvider.of<AppState>(context);
                Navigator.pop(context); // Pop first to avoid async gap
                await appState.addGroceryItem(controller.text);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final favorites = appState.favoriteRecipes;
          if (favorites.isEmpty) {
            return const Center(child: Text('No favorites yet!'));
          }

          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final recipe = favorites[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Image.network(
                    recipe.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                    ),
                  ),
                  title: Text(recipe.name),
                  subtitle: Text('${recipe.totalTime}min'),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () async {
                      await appState.toggleFavorite(recipe);
                    },
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailScreen(recipe: recipe),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

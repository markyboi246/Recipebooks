import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/grocery_item.dart';
import '../models/recipe.dart';
import '../services/database_helper.dart';

class GroceryListProvider with ChangeNotifier {
  List<GroceryItem> _items = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final _uuid = const Uuid();

  GroceryListProvider() {
    loadGroceryList();
  }

  List<GroceryItem> get items => _items;

  List<GroceryItem> getItemsByCategory(GroceryCategory category) {
    return _items.where((item) => item.category == category).toList();
  }

  Future<void> loadGroceryList() async {
    _items = await _dbHelper.getGroceryItems();
    notifyListeners();
  }

  Future<void> addItem(GroceryItem item) async {
    _items.add(item);
    await _dbHelper.addGroceryItem(item);
    notifyListeners();
  }

  Future<void> addCustomItem(String name, String quantity, GroceryCategory category) async {
    final item = GroceryItem(
      id: _uuid.v4(),
      name: name,
      quantity: quantity,
      category: category,
    );
    await addItem(item);
  }

  Future<void> toggleItem(GroceryItem item) async {
    item.isChecked = !item.isChecked;
    await _dbHelper.updateGroceryItem(item);
    notifyListeners();
  }

  Future<void> removeItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    await _dbHelper.deleteGroceryItem(id);
    notifyListeners();
  }

  Future<void> clearList() async {
    _items.clear();
    await _dbHelper.clearGroceryList();
    notifyListeners();
  }

  Future<void> clearCheckedItems() async {
    final checkedItems = _items.where((item) => item.isChecked).toList();
    for (var item in checkedItems) {
      await removeItem(item.id);
    }
  }

  Future<void> generateFromRecipes(List<Recipe> recipes) async {
    // Clear existing list
    await clearList();

    // Aggregate all ingredients
    Map<String, Map<String, dynamic>> aggregatedIngredients = {};

    for (var recipe in recipes) {
      for (var ingredient in recipe.ingredients) {
        // Simple ingredient parsing (you can enhance this)
        final cleanIngredient = ingredient.trim();

        if (aggregatedIngredients.containsKey(cleanIngredient)) {
          // Ingredient already exists - for now, just increment a counter
          aggregatedIngredients[cleanIngredient]!['count'] =
              (aggregatedIngredients[cleanIngredient]!['count'] as int) + 1;
        } else {
          aggregatedIngredients[cleanIngredient] = {
            'count': 1,
            'ingredient': cleanIngredient,
          };
        }
      }
    }

    // Convert to grocery items
    for (var entry in aggregatedIngredients.values) {
      final ingredient = entry['ingredient'] as String;
      final count = entry['count'] as int;

      final category = _categorizeIngredient(ingredient);
      final quantity = count > 1 ? '${count}x' : '';

      final item = GroceryItem(
        id: _uuid.v4(),
        name: ingredient,
        quantity: quantity,
        category: category,
      );

      await addItem(item);
    }
  }

  GroceryCategory _categorizeIngredient(String ingredient) {
    final lower = ingredient.toLowerCase();

    // Proteins
    if (lower.contains('chicken') ||
        lower.contains('beef') ||
        lower.contains('pork') ||
        lower.contains('salmon') ||
        lower.contains('shrimp') ||
        lower.contains('fish') ||
        lower.contains('steak') ||
        lower.contains('tofu') ||
        lower.contains('egg')) {
      return GroceryCategory.proteins;
    }

    // Produce
    if (lower.contains('lettuce') ||
        lower.contains('tomato') ||
        lower.contains('onion') ||
        lower.contains('pepper') ||
        lower.contains('spinach') ||
        lower.contains('kale') ||
        lower.contains('broccoli') ||
        lower.contains('carrot') ||
        lower.contains('cucumber') ||
        lower.contains('avocado') ||
        lower.contains('mango') ||
        lower.contains('lemon') ||
        lower.contains('lime') ||
        lower.contains('cilantro') ||
        lower.contains('basil') ||
        lower.contains('parsley') ||
        lower.contains('garlic') ||
        lower.contains('ginger') ||
        lower.contains('mushroom') ||
        lower.contains('asparagus') ||
        lower.contains('zucchini') ||
        lower.contains('cauliflower')) {
      return GroceryCategory.produce;
    }

    // Grains
    if (lower.contains('rice') ||
        lower.contains('quinoa') ||
        lower.contains('pasta') ||
        lower.contains('bread') ||
        lower.contains('tortilla') ||
        lower.contains('noodle')) {
      return GroceryCategory.grains;
    }

    // Dairy
    if (lower.contains('milk') ||
        lower.contains('cheese') ||
        lower.contains('yogurt') ||
        lower.contains('butter') ||
        lower.contains('cream')) {
      return GroceryCategory.dairy;
    }

    // Pantry
    if (lower.contains('oil') ||
        lower.contains('sauce') ||
        lower.contains('salt') ||
        lower.contains('pepper') ||
        lower.contains('spice') ||
        lower.contains('sugar') ||
        lower.contains('flour') ||
        lower.contains('vinegar') ||
        lower.contains('soy sauce') ||
        lower.contains('honey') ||
        lower.contains('maple syrup')) {
      return GroceryCategory.pantry;
    }

    return GroceryCategory.other;
  }

  int get totalItems => _items.length;
  int get checkedItems => _items.where((item) => item.isChecked).length;
  int get uncheckedItems => totalItems - checkedItems;
}

import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../utils/sample_data.dart';

class RecipeProvider with ChangeNotifier {
  List<Recipe> _recipes = [];
  List<Recipe> _filteredRecipes = [];
  DietaryCategory _selectedCategory = DietaryCategory.all;
  String _searchQuery = '';
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  RecipeProvider() {
    loadRecipes();
  }

  List<Recipe> get recipes => _filteredRecipes;
  DietaryCategory get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> loadRecipes() async {
    // Try to load recipes from database first
    final dbRecipes = await _dbHelper.getAllRecipes();

    if (dbRecipes.isEmpty) {
      // If database is empty, load sample data and save to database
      _recipes = SampleData.getSampleRecipes();
      await _dbHelper.insertRecipes(_recipes);
    } else {
      // Use recipes from database
      _recipes = dbRecipes;
    }

    // Load favorite status from database
    final favoriteIds = await _dbHelper.getFavoriteRecipeIds();
    for (var recipe in _recipes) {
      recipe.isFavorite = favoriteIds.contains(recipe.id);
    }

    _applyFilters();
    notifyListeners();
  }

  void setCategory(DietaryCategory category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredRecipes = _recipes.where((recipe) {
      // Category filter
      bool matchesCategory = _selectedCategory == DietaryCategory.all ||
          recipe.category == _selectedCategory;

      // Search filter
      bool matchesSearch = _searchQuery.isEmpty ||
          recipe.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          recipe.description.toLowerCase().contains(_searchQuery.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    recipe.isFavorite = !recipe.isFavorite;

    if (recipe.isFavorite) {
      await _dbHelper.addFavorite(recipe.id);
    } else {
      await _dbHelper.removeFavorite(recipe.id);
    }

    notifyListeners();
  }

  List<Recipe> getFavoriteRecipes() {
    return _recipes.where((recipe) => recipe.isFavorite).toList();
  }

  Recipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Recipe> getRecipesByIds(List<String> ids) {
    return _recipes.where((recipe) => ids.contains(recipe.id)).toList();
  }

  List<Recipe> getFeaturedRecipes({int count = 3}) {
    final sorted = List<Recipe>.from(_recipes)
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(count).toList();
  }
}

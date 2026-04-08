import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../services/api_service.dart';
import '../services/constants.dart';
import '../services/local_db_service.dart';

enum HomeState { idle, loading, success, error }

class HomeViewModel extends ChangeNotifier {
  final LocalDbService _db;
  final ApiService _api = ApiService();

  String _selectedItem = 'coffee';
  String _difficulty = 'easy';
  final List<String> _ingredients = [];
  String _extraNotes = '';

  HomeState _state = HomeState.idle;
  String _errorMessage = '';
  RecipeModel? _lastRecipe;

  HomeViewModel(this._db);

  // ─── Getters ───────────────────────────────────────────────────────────────
  String get selectedItem => _selectedItem;
  String get category => AppConstants.categoryForItem(_selectedItem);
  String get difficulty => _difficulty;
  List<String> get ingredients => List.unmodifiable(_ingredients);
  String get extraNotes => _extraNotes;
  HomeState get state => _state;
  String get errorMessage => _errorMessage;
  RecipeModel? get lastRecipe => _lastRecipe;
  bool get isLoading => _state == HomeState.loading;

  // ─── Setters ───────────────────────────────────────────────────────────────
  void setSelectedItem(String value) {
    if (_selectedItem == value) return;
    _selectedItem = value;
    notifyListeners();
  }

  void setDifficulty(String value) {
    if (_difficulty == value) return;
    _difficulty = value;
    notifyListeners();
  }

  void addIngredient(String ingredient) {
    final trimmed = ingredient.trim();
    if (trimmed.isEmpty) return;
    if (_ingredients.contains(trimmed)) return;
    _ingredients.add(trimmed);
    notifyListeners();
  }

  void removeIngredient(String ingredient) {
    _ingredients.remove(ingredient);
    notifyListeners();
  }

  void setExtraNotes(String value) {
    _extraNotes = value;
  }

  void reset() {
    _state = HomeState.idle;
    _errorMessage = '';
    notifyListeners();
  }

  // ─── Generate ──────────────────────────────────────────────────────────────
  Future<RecipeModel?> generateRecipe({
    required String apiKey,
    required String languageCode,
  }) async {
    _state = HomeState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      final recipe = await _api.generateRecipe(
        apiKey: apiKey,
        category: category,
        itemType: _selectedItem,
        difficulty: _difficulty,
        ingredients: List.from(_ingredients),
        extraNotes: _extraNotes,
        languageCode: languageCode,
      );

      await _db.saveToHistory(recipe);
      _lastRecipe = recipe;
      _state = HomeState.success;
      notifyListeners();
      return recipe;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = HomeState.error;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = e.toString();
      _state = HomeState.error;
      notifyListeners();
      return null;
    }
  }
}

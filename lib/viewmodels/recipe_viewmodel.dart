import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../services/local_db_service.dart';

class RecipeViewModel extends ChangeNotifier {
  final LocalDbService _db;

  List<RecipeModel> _history = [];
  List<RecipeModel> _favorites = [];

  RecipeViewModel(this._db) {
    _load();
  }

  List<RecipeModel> get history => _history;
  List<RecipeModel> get favorites => _favorites;

  void _load() {
    _history = _db.getHistory();
    _favorites = _db.getFavorites();
  }

  void refresh() {
    _history = _db.getHistory();
    _favorites = _db.getFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite(RecipeModel recipe) async {
    if (_db.isFavorite(recipe.id)) {
      await _db.removeFromFavorites(recipe.id);
    } else {
      await _db.saveToFavorites(recipe);
    }
    refresh();
  }

  bool isFavorite(String id) => _db.isFavorite(id);

  Future<void> saveFeedback(String id, bool liked) async {
    await _db.saveFeedback(id, liked);
    refresh();
  }

  Future<void> deleteFromHistory(String id) async {
    await _db.deleteFromHistory(id);
    refresh();
  }

  Future<void> clearHistory() async {
    await _db.clearHistory();
    refresh();
  }
}

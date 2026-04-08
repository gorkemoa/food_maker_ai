import 'package:hive_flutter/hive_flutter.dart';
import '../models/recipe_model.dart';
import 'constants.dart';

class LocalDbService {
  Box get _historyBox => Hive.box(AppConstants.historyBoxName);
  Box get _favoritesBox => Hive.box(AppConstants.favoritesBoxName);

  // ─── HISTORY ───────────────────────────────────────────────────────────────

  Future<void> saveToHistory(RecipeModel recipe) async {
    await _historyBox.put(recipe.id, recipe.toMap());
  }

  List<RecipeModel> getHistory() {
    return _historyBox.values
        .map((v) => RecipeModel.fromMap(Map<dynamic, dynamic>.from(v as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> deleteFromHistory(String id) async {
    await _historyBox.delete(id);
  }

  Future<void> clearHistory() async {
    await _historyBox.clear();
  }

  // ─── FAVORITES ─────────────────────────────────────────────────────────────

  Future<void> saveToFavorites(RecipeModel recipe) async {
    final updated = recipe.copyWith(isFavorite: true);
    await _favoritesBox.put(updated.id, updated.toMap());
    // Also update history entry
    if (_historyBox.containsKey(recipe.id)) {
      final histMap = Map<dynamic, dynamic>.from(
          _historyBox.get(recipe.id) as Map);
      histMap['isFavorite'] = true;
      await _historyBox.put(recipe.id, histMap);
    }
  }

  Future<void> removeFromFavorites(String id) async {
    await _favoritesBox.delete(id);
    // Also update history entry
    if (_historyBox.containsKey(id)) {
      final histMap =
          Map<dynamic, dynamic>.from(_historyBox.get(id) as Map);
      histMap['isFavorite'] = false;
      await _historyBox.put(id, histMap);
    }
  }

  List<RecipeModel> getFavorites() {
    return _favoritesBox.values
        .map((v) => RecipeModel.fromMap(Map<dynamic, dynamic>.from(v as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool isFavorite(String id) => _favoritesBox.containsKey(id);

  // ─── FEEDBACK ──────────────────────────────────────────────────────────────

  Future<void> saveFeedback(String id, bool liked) async {
    if (_historyBox.containsKey(id)) {
      final map =
          Map<dynamic, dynamic>.from(_historyBox.get(id) as Map);
      map['liked'] = liked;
      await _historyBox.put(id, map);
    }
    if (_favoritesBox.containsKey(id)) {
      final map =
          Map<dynamic, dynamic>.from(_favoritesBox.get(id) as Map);
      map['liked'] = liked;
      await _favoritesBox.put(id, map);
    }
  }
}

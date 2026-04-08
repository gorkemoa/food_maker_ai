class AppConstants {
  AppConstants._();

  static const String appName = 'GustoAI';
  static const String appVersion = '1.0.0';

  // xAI API
  static const String apiBaseUrl = 'https://api.x.ai/v1';
  static const String aiModel = 'grok-4-fast';
  static const int maxTokens = 2000;
  static const double temperature = 0.85;

  // SharedPreferences keys
  static const String apiKeyPref = 'xai_api_key';
  static const String languageCodePref = 'language_code';
  static const String themeModeKey = 'theme_mode';

  // Hive box names
  static const String historyBoxName = 'history';
  static const String favoritesBoxName = 'favorites';

  // Supported languages
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'tr', 'name': 'Türkçe', 'flag': '🇹🇷'},
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
    {'code': 'de', 'name': 'Deutsch', 'flag': '🇩🇪'},
    {'code': 'es', 'name': 'Español', 'flag': '🇪🇸'},
    {'code': 'pt', 'name': 'Português', 'flag': '🇧🇷'},
    {'code': 'id', 'name': 'Bahasa Indonesia', 'flag': '🇮🇩'},
  ];

  static const String defaultLanguage = 'tr';

  // Broad categories (kept for backward-compat)
  static const String categoryBeverage = 'beverage';
  static const String categoryFood = 'food';

  // Difficulties
  static const String difficultyEasy = 'easy';
  static const String difficultyMedium = 'medium';
  static const String difficultyHard = 'hard';

  /// All selectable recipe items. 'key' is sent to AI and stored in the model.
  static const List<Map<String, String>> recipeItems = [
    // ── Beverages ──────────────────────────────────────────────────────────
    {'key': 'coffee',        'emoji': '☕', 'category': 'beverage'},
    {'key': 'tea',           'emoji': '🍵', 'category': 'beverage'},
    {'key': 'smoothie',      'emoji': '🥤', 'category': 'beverage'},
    {'key': 'lemonade',      'emoji': '🍋', 'category': 'beverage'},
    {'key': 'cocktail',      'emoji': '🍹', 'category': 'beverage'},
    {'key': 'milkshake',     'emoji': '🥛', 'category': 'beverage'},
    {'key': 'hot_chocolate', 'emoji': '🍫', 'category': 'beverage'},
    {'key': 'bubble_tea',    'emoji': '🧋', 'category': 'beverage'},
    {'key': 'juice',         'emoji': '🍊', 'category': 'beverage'},
    // ── Foods ────────────────────────────────────────────────────────────
    {'key': 'pasta',     'emoji': '🍝', 'category': 'food'},
    {'key': 'soup',      'emoji': '🍜', 'category': 'food'},
    {'key': 'salad',     'emoji': '🥗', 'category': 'food'},
    {'key': 'sandwich',  'emoji': '🥪', 'category': 'food'},
    {'key': 'pizza',     'emoji': '🍕', 'category': 'food'},
    {'key': 'cake',      'emoji': '🍰', 'category': 'food'},
    {'key': 'rice',      'emoji': '🍚', 'category': 'food'},
    {'key': 'breakfast', 'emoji': '🍳', 'category': 'food'},
    {'key': 'burger',    'emoji': '🍔', 'category': 'food'},
    {'key': 'dessert',   'emoji': '🧁', 'category': 'food'},
    {'key': 'stew',      'emoji': '🥘', 'category': 'food'},
    {'key': 'wrap',      'emoji': '🌯', 'category': 'food'},
  ];

  /// Returns the emoji for a given item key (or a fallback).
  static String emojiForItem(String key) {
    for (final item in recipeItems) {
      if (item['key'] == key) return item['emoji']!;
    }
    return '🍴';
  }

  /// Returns the broad category ('beverage' or 'food') for an item key.
  static String categoryForItem(String key) {
    for (final item in recipeItems) {
      if (item['key'] == key) return item['category']!;
    }
    return categoryBeverage;
  }
}

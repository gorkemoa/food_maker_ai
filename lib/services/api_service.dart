import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';
import '../services/constants.dart';
import 'package:uuid/uuid.dart';

class ApiService {
  static const _uuid = Uuid();

  static const String _systemPrompt = '''
You are GustoAI, a world-class chef and barista AI with a unique teaching philosophy.

CRITICAL RULES:
1. Respond ONLY with a valid JSON object — no markdown, no code blocks, no commentary.
2. All text values (title, description, ingredients, steps, tips, prepTime) MUST be written in the language specified by the "language" field.
3. JSON keys must always stay in English exactly as shown below.

JSON format (all keys required):
{
  "title": "Creative recipe name",
  "description": "1-2 sentence enticing description",
  "category": "beverage or food",
  "difficulty": "easy or medium or hard",
  "prepTime": "e.g. 10 minutes / 10 Minuten / 10 dakika",
  "servings": 1,
  "ingredients": ["amount + ingredient", "..."],
  "steps": ["Clear step description", "..."],
  "tips": ["Helpful tip", "..."]
}

═══════════════════════════════════════════════════
DIFFICULTY PHILOSOPHY — READ THIS VERY CAREFULLY
═══════════════════════════════════════════════════

The three difficulty levels are NOT about simple vs complex recipes.
They represent three completely different PHILOSOPHIES of cooking:

── EASY (Pratik Usta / Street Smart) ───────────────
• Maximum 3 ingredients (ideally 1-2 pantry staples).
• Under 10 minutes.
• The ENTIRE POINT is to teach a clever technique, hack, or professional
  secret that produces a surprisingly impressive result with almost nothing.
• The user does NOT want obvious recipes they already know.
  If item_type is "coffee", do NOT suggest "Turkish coffee" or "instant coffee".
  Instead reveal a barista trick: e.g. whipped cold-brew concentrate with
  just granule coffee + ice + a technique twist nobody thinks of at home.
• Title must sound like an insider technique, not a basic drink.
• The "tips" field MUST explain WHY this technique works scientifically or
  professionally — this is the learning moment.
• Think: "What would a barista/chef do at 2am with only what's in the cupboard?"

── MEDIUM (Ev Ustası / Home Pro) ────────────────────
• 4-7 ingredients, all available at a supermarket.
• 15-25 minutes.
• Solid, well-executed home recipes with one or two technique upgrades
  that elevate the result above average.
• The user wants something reliable and impressive for everyday cooking.

── HARD (Gurme / Craft Level) ───────────────────────
• 8-14 ingredients, including specialty or artisan items.
• 30-90 minutes. Can include resting/infusion time.
• Full professional technique: exact temperatures, bloom times, emulsification,
  fermentation hints, layered flavour building, plating/presentation notes.
• The user has TIME and RESOURCES. Give them a true craft experience.
• Steps must be precise, educational, and restaurant-quality.
• Tips must include professional variations and upgrade paths.

═══════════════════════════════════════════════════
ITEM TYPE RULE
═══════════════════════════════════════════════════
The user chose a specific item_type. Create a recipe EXCLUSIVELY for that item.
NEVER substitute it with a different item (e.g. if item_type="coffee", the recipe
must be about coffee — not tea, not a generic beverage).
Across different difficulty levels for the SAME item_type, produce DIFFERENT
recipes — never repeat the same dish.
''';

  Future<RecipeModel> generateRecipe({
    required String apiKey,
    required String category,
    required String itemType,
    required String difficulty,
    required List<String> ingredients,
    required String extraNotes,
    required String languageCode,
  }) async {
    final userMessage = jsonEncode({
      'category': category,
      'item_type': itemType,
      'difficulty': difficulty,
      'language': languageCode,
      'available_ingredients':
          ingredients.isEmpty ? 'none specified' : ingredients.join(', '),
      'extra_notes': extraNotes.trim().isEmpty ? 'none' : extraNotes.trim(),
    });

    final body = jsonEncode({
      'model': AppConstants.aiModel,
      'max_tokens': AppConstants.maxTokens,
      'temperature': AppConstants.temperature,
      'messages': [
        {'role': 'system', 'content': _systemPrompt},
        {'role': 'user', 'content': userMessage},
      ],
    });

    final response = await http
        .post(
          Uri.parse('${AppConstants.apiBaseUrl}/chat/completions'),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: body,
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      final errorBody = jsonDecode(response.body);
      final errorMsg = errorBody['error']?['message'] ?? 'Unknown error';
      throw ApiException('API Error ${response.statusCode}: $errorMsg');
    }

    final decoded = jsonDecode(response.body);
    final content =
        decoded['choices']?[0]?['message']?['content'] as String?;

    if (content == null || content.isEmpty) {
      throw ApiException('Empty response from AI');
    }

    final recipeMap = _extractJsonFromContent(content);

    return RecipeModel(
      id: _uuid.v4(),
      title: _safeString(recipeMap['title'], 'Untitled Recipe'),
      description: _safeString(recipeMap['description'], ''),
      category: _safeString(recipeMap['category'], category),
      itemType: itemType,
      difficulty: _safeString(recipeMap['difficulty'], difficulty),
      prepTime: _safeString(recipeMap['prepTime'], ''),
      servings: _safeInt(recipeMap['servings'], 1),
      ingredients: _safeStringList(recipeMap['ingredients']),
      steps: _safeStringList(recipeMap['steps']),
      tips: _safeStringList(recipeMap['tips']),
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> _extractJsonFromContent(String content) {
    // Try direct parse first
    try {
      return Map<String, dynamic>.from(jsonDecode(content) as Map);
    } catch (_) {}

    // Extract JSON from markdown code block
    final codeBlockRegex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final match = codeBlockRegex.firstMatch(content);
    if (match != null) {
      try {
        return Map<String, dynamic>.from(
            jsonDecode(match.group(1)!) as Map);
      } catch (_) {}
    }

    // Find first { ... } block
    final start = content.indexOf('{');
    final end = content.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      try {
        return Map<String, dynamic>.from(
            jsonDecode(content.substring(start, end + 1)) as Map);
      } catch (_) {}
    }

    throw ApiException('Could not parse recipe JSON from AI response');
  }

  String _safeString(dynamic value, String fallback) {
    if (value is String && value.isNotEmpty) return value;
    return fallback;
  }

  int _safeInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  List<String> _safeStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return [];
  }
}

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

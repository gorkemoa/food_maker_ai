class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final String prepTime;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> tips;
  final String itemType;
  bool isFavorite;
  bool? liked;
  final DateTime createdAt;

  RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.prepTime,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.tips,
    this.itemType = '',
    this.isFavorite = false,
    this.liked,
    required this.createdAt,
  });

  factory RecipeModel.fromMap(Map<dynamic, dynamic> map) {
    return RecipeModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? 'food',
      difficulty: map['difficulty'] as String? ?? 'medium',
      prepTime: map['prepTime'] as String? ?? '',
      servings: map['servings'] as int? ?? 1,
      ingredients: List<String>.from(map['ingredients'] as List? ?? []),
      steps: List<String>.from(map['steps'] as List? ?? []),
      tips: List<String>.from(map['tips'] as List? ?? []),
      itemType: map['itemType'] as String? ?? '',
      isFavorite: map['isFavorite'] as bool? ?? false,
      liked: map['liked'] as bool?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'prepTime': prepTime,
      'servings': servings,
      'ingredients': ingredients,
      'steps': steps,
      'tips': tips,
      'itemType': itemType,
      'isFavorite': isFavorite,
      'liked': liked,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  RecipeModel copyWith({
    bool? isFavorite,
    bool? liked,
  }) {
    return RecipeModel(
      id: id,
      title: title,
      description: description,
      category: category,
      difficulty: difficulty,
      prepTime: prepTime,
      servings: servings,
      ingredients: List.from(ingredients),
      steps: List.from(steps),
      tips: List.from(tips),
      itemType: itemType,
      isFavorite: isFavorite ?? this.isFavorite,
      liked: liked ?? this.liked,
      createdAt: createdAt,
    );
  }
}

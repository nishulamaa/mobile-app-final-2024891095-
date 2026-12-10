class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];

    // TheMealDB stores ingredients and measures in 20 separate fields.
    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final amount = measure?.toString().trim() ?? '';
        final name = ingredient.toString().trim();
        ingredients.add(amount.isEmpty ? name : '$amount $name');
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? 'Unknown meal').toString(),
      imageUrl: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      youtubeUrl: (json['strYoutube'] ?? '').toString(),
      ingredients: ingredients,
    );
  }

  // Used to save a complete meal in shared_preferences.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': imageUrl,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtubeUrl,
      'savedIngredients': ingredients,
    };
  }

  factory Meal.fromSavedJson(Map<String, dynamic> json) {
    final savedIngredients = json['savedIngredients'];
    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] ?? '').toString(),
      imageUrl: (json['strMealThumb'] ?? '').toString(),
      category: (json['strCategory'] ?? '').toString(),
      area: (json['strArea'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      youtubeUrl: (json['strYoutube'] ?? '').toString(),
      ingredients: savedIngredients is List
          ? savedIngredients.map((item) => item.toString()).toList()
          : const [],
    );
  }
}

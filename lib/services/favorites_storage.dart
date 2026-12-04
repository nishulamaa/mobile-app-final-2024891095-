import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';

  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw.map((item) {
      final json = jsonDecode(item) as Map<String, dynamic>;
      return Meal.fromJson(json);
    }).toList();
  }

  Future<void> saveFavorites(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final values = meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList(_key, values);
  }
}

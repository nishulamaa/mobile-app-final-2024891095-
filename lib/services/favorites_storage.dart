import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  static const String _storageKey = 'favorite_meals';
  static final Map<String, Meal> _favorites = {};
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static bool _loaded = false;
  static Future<void>? _loading;

  static List<Meal> get favorites => _favorites.values.toList();

  static bool isFavorite(String mealId) => _favorites.containsKey(mealId);

  static Future<void> loadFavorites() {
    if (_loaded) return Future.value();
    if (_loading != null) return _loading!;
    _loading = _loadFromStorage();
    return _loading!;
  }

  static Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey) ?? [];
      _favorites.clear();

      for (final item in saved) {
        try {
          final json = jsonDecode(item) as Map<String, dynamic>;
          final meal = Meal.fromSavedJson(json);
          if (meal.id.isNotEmpty) _favorites[meal.id] = meal;
        } catch (_) {
          // Ignore damaged entries so one bad item cannot break favorites.
        }
      }
      _loaded = true;
      revision.value++;
    } finally {
      _loading = null;
    }
  }

  static Future<void> toggleFavorite(Meal meal) async {
    await loadFavorites();
    if (_favorites.containsKey(meal.id)) {
      _favorites.remove(meal.id);
    } else {
      _favorites[meal.id] = meal;
    }
    await _save();
    revision.value++;
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = _favorites.values
        .map((meal) => jsonEncode(meal.toJson()))
        .toList();
    await prefs.setStringList(_storageKey, saved);
  }
}

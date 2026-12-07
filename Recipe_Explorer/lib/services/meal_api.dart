import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<dynamic> _get(String endpoint) async {
    final uri = Uri.parse('$_baseUrl/$endpoint');
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode}). Please try again.');
    }
    return jsonDecode(response.body);
  }

  Future<List<MealCategory>> getCategories() async {
    final data = await _get('categories.php') as Map<String, dynamic>;
    final items = (data['categories'] as List?) ?? [];
    return items.map((e) => MealCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php?c=${Uri.encodeQueryComponent(category)}') as Map<String, dynamic>;
    final items = (data['meals'] as List?) ?? [];
    return items.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Meal> getMealDetails(String id) async {
    final data = await _get('lookup.php?i=${Uri.encodeQueryComponent(id)}') as Map<String, dynamic>;
    final items = (data['meals'] as List?) ?? [];
    if (items.isEmpty) throw Exception('Recipe details were not found.');
    return Meal.fromJson(items.first as Map<String, dynamic>);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}') as Map<String, dynamic>;
    final items = (data['meals'] as List?) ?? [];
    return items.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
  }
}

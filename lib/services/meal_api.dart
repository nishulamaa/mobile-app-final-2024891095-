import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final response = await http
        .get(Uri.parse('$baseUrl/categories.php'))
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Could not load categories. Please try again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['categories'] as List? ?? [];
    return list
        .map((item) => Category.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final uri = Uri.parse('$baseUrl/filter.php').replace(
      queryParameters: {'c': category},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Could not load meals. Please try again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List? ?? [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Meal> fetchMealDetails(String id) async {
    final uri = Uri.parse('$baseUrl/lookup.php').replace(
      queryParameters: {'i': id},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Could not load recipe details. Please try again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final meals = data['meals'] as List?;
    if (meals == null || meals.isEmpty) {
      throw Exception('Recipe details were not found.');
    }
    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$baseUrl/search.php').replace(
      queryParameters: {'s': query},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Search failed. Please try again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['meals'] as List? ?? [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  test('Meal.fromJson reads meal details and ingredients', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken',
      'strMealThumb': 'https://example.com/meal.jpg',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'Cook until done.',
      'strIngredient1': 'Chicken',
      'strMeasure1': '1 breast',
      'strIngredient2': 'Soy sauce',
      'strMeasure2': '2 tbsp',
      'strIngredient3': '',
      'strMeasure3': '',
    });

    expect(meal.id, '52772');
    expect(meal.name, 'Teriyaki Chicken');
    expect(meal.ingredients, ['Chicken', 'Soy sauce']);
    expect(meal.measures, ['1 breast', '2 tbsp']);
  });

  test('Meal JSON serialization preserves ingredients', () {
    const original = Meal(
      id: '1',
      name: 'Test meal',
      imageUrl: 'https://example.com/test.jpg',
      ingredients: ['Rice', 'Egg'],
      measures: ['1 cup', '2'],
    );

    final restored = Meal.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.ingredients, original.ingredients);
    expect(restored.measures, original.measures);
  });
}

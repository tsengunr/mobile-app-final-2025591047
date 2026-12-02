import 'package:flutter_test/flutter_test.dart';
import 'package:chrome_plate/models/category.dart';
import 'package:chrome_plate/models/meal.dart';

void main() {
  test('Category parses JSON correctly', () {
    final category = Category.fromJson({
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.png',
      'strCategoryDescription': 'Beef recipes',
    });

    expect(category.id, '1');
    expect(category.name, 'Beef');
    expect(category.imageUrl, 'https://example.com/beef.png');
    expect(category.description, 'Beef recipes');
  });

  test('Meal parses partial JSON correctly', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strMealThumb': 'https://example.com/chicken.png',
    });

    expect(meal.id, '52772');
    expect(meal.name, 'Teriyaki Chicken Casserole');
    expect(meal.imageUrl, 'https://example.com/chicken.png');
    expect(meal.category, isNull);
    expect(meal.area, isNull);
    expect(meal.instructions, isNull);
    expect(meal.youtubeUrl, isNull);
    expect(meal.ingredients, isEmpty);
  });

  test('Meal parses full JSON correctly', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strMealThumb': 'https://example.com/chicken.png',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'Cook the chicken.',
      'strYoutube': 'https://youtube.com/example',
      'strIngredient1': 'Chicken',
      'strMeasure1': '200 g',
      'strIngredient2': 'Soy Sauce',
      'strMeasure2': '2 tbsp',
      'strIngredient3': '',
      'strMeasure3': '',
      'strIngredient4': null,
      'strIngredient5': 'Salt',
      'strMeasure5': null,
    });

    expect(meal.category, 'Chicken');
    expect(meal.area, 'Japanese');
    expect(meal.instructions, 'Cook the chicken.');
    expect(meal.youtubeUrl, 'https://youtube.com/example');

    expect(meal.ingredients, ['200 g Chicken', '2 tbsp Soy Sauce', 'Salt']);
  });
}

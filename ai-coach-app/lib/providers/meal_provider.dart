import 'package:flutter/foundation.dart';

class MealProvider with ChangeNotifier {
  Map<String, dynamic>? _mealPlan;
  bool _loading = false;

  Map<String, dynamic>? get mealPlan => _mealPlan;
  bool get loading => _loading;

  Future<void> generateMealPlan(Map<String, dynamic> userData) async {
    _loading = true;
    notifyListeners();

    // TODO: Call API to generate meal plan
    await Future.delayed(Duration(seconds: 2));

    _mealPlan = {
      'monday': {
        'breakfast': {'name': 'Овсянка с ягодами', 'calories': 350, 'protein': 12, 'fat': 8, 'carbs': 55},
        'lunch': {'name': 'Куриная грудка с рисом', 'calories': 500, 'protein': 45, 'fat': 10, 'carbs': 50},
        'dinner': {'name': 'Салат с лососем', 'calories': 400, 'protein': 35, 'fat': 20, 'carbs': 15},
      },
      'tuesday': {
        'breakfast': {'name': 'Яичница с тостом', 'calories': 380, 'protein': 20, 'fat': 18, 'carbs': 30},
        'lunch': {'name': 'Гречка с овощами', 'calories': 450, 'protein': 15, 'fat': 12, 'carbs': 65},
        'dinner': {'name': 'Творог с фруктами', 'calories': 300, 'protein': 25, 'fat': 5, 'carbs': 35},
      },
    };

    _loading = false;
    notifyListeners();
  }
}

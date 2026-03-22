import 'package:flutter/foundation.dart';

class WorkoutProvider with ChangeNotifier {
  Map<String, dynamic>? _workoutPlan;
  bool _loading = false;

  Map<String, dynamic>? get workoutPlan => _workoutPlan;
  bool get loading => _loading;

  Future<void> generateWorkoutPlan(Map<String, dynamic> userData) async {
    _loading = true;
    notifyListeners();

    // TODO: Call API to generate workout plan
    await Future.delayed(Duration(seconds: 2));

    _workoutPlan = {
      'monday': {
        'name': 'Верх тела',
        'exercises': [
          {'name': 'Отжимания', 'sets': 3, 'reps': 15},
          {'name': 'Подтягивания', 'sets': 3, 'reps': 8},
          {'name': 'Жим лёжа', 'sets': 3, 'reps': 12},
        ],
        'duration': 45,
      },
      'tuesday': {
        'name': 'Низ тела',
        'exercises': [
          {'name': 'Приседания', 'sets': 4, 'reps': 20},
          {'name': 'Выпады', 'sets': 3, 'reps': 12},
          {'name': 'Становая тяга', 'sets': 3, 'reps': 10},
        ],
        'duration': 50,
      },
    };

    _loading = false;
    notifyListeners();
  }
}

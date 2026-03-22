import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/meal_provider.dart';
import '../providers/workout_provider.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final meals = context.watch<MealProvider>();
    final workouts = context.watch<WorkoutProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('AI Coach'),
        actions: [IconButton(icon: Icon(Icons.settings), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Приветствие
            Text('Привет, ${user['name'] ?? ''}! 👋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(_getGoalText(user['goal']), style: TextStyle(color: Colors.grey)),
            SizedBox(height: 24),
            
            // Карточки
            Row(
              children: [
                Expanded(child: _buildCard(
                  icon: Icons.restaurant,
                  title: 'Питание',
                  subtitle: meals.mealPlan != null ? 'План готов' : 'Нажмите для плана',
                  color: Colors.orange,
                  onTap: () => meals.generateMealPlan(user),
                  loading: meals.loading,
                )),
                SizedBox(width: 12),
                Expanded(child: _buildCard(
                  icon: Icons.fitness_center,
                  title: 'Тренировки',
                  subtitle: workouts.workoutPlan != null ? 'План готов' : 'Нажмите для плана',
                  color: Colors.blue,
                  onTap: () => workouts.generateWorkoutPlan(user),
                  loading: workouts.loading,
                )),
              ],
            ),
            SizedBox(height: 24),
            
            // Прогресс
            Text('Прогресс', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            _buildProgressCard(user),
          ],
        ),
      ),
    );
  }

  String _getGoalText(goal) {
    switch (goal) {
      case 'lose_weight': return 'Сегодня отличный день для похудения!';
      case 'gain_muscle': return 'Время набирать форму!';
      case 'maintain': return 'Поддерживаем форму!';
      default: return '';
    }
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool loading,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              SizedBox(height: 8),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              loading 
                ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard(Map<String, dynamic> user) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProgressRow('Вес', '${user['weight'] ?? 0} кг'),
            _buildProgressRow('Рост', '${user['height'] ?? 0} см'),
            _buildProgressRow('Цель', _getGoalName(user['goal'])),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _getGoalName(goal) {
    switch (goal) {
      case 'lose_weight': return 'Похудение';
      case 'gain_muscle': return 'Масса';
      case 'maintain': return 'Поддержание';
      default: return '-';
    }
  }
}

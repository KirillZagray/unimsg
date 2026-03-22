import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  
  String _goal = 'lose_weight';
  String _gender = 'male';
  String _activity = 'medium';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 40),
                Icon(Icons.fitness_center, size: 80, color: Colors.green),
                SizedBox(height: 16),
                Text('AI Coach',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center),
                Text('Диетолог + Тренер в одном приложении',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center),
                SizedBox(height: 40),
                
                // Имя
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: 'Ваше имя', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Введите имя' : null,
                ),
                SizedBox(height: 16),
                
                // Пол
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: InputDecoration(labelText: 'Пол', border: OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'male', child: Text('Мужской')),
                    DropdownMenuItem(value: 'female', child: Text('Женский')),
                  ],
                  onChanged: (v) => setState(() => _gender = v!),
                ),
                SizedBox(height: 16),
                
                // Возраст
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Возраст', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Введите возраст' : null,
                ),
                SizedBox(height: 16),
                
                // Рост
                TextFormField(
                  controller: _heightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Рост (см)', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Введите рост' : null,
                ),
                SizedBox(height: 16),
                
                // Вес
                TextFormField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Вес (кг)', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.isEmpty ? 'Введите вес' : null,
                ),
                SizedBox(height: 16),
                
                // Цель
                DropdownButtonFormField<String>(
                  value: _goal,
                  decoration: InputDecoration(labelText: 'Цель', border: OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'lose_weight', child: 'Похудеть'),
                    DropdownMenuItem(value: 'gain_muscle', child: 'Набрать массу'),
                    DropdownMenuItem(value: 'maintain', child: 'Поддержать форму'),
                  ],
                  onChanged: (v) => setState(() => _goal = v!),
                ),
                SizedBox(height: 16),
                
                // Активность
                DropdownButtonFormField<String>(
                  value: _activity,
                  decoration: InputDecoration(labelText: 'Уровень активности', border: OutlineInputBorder()),
                  items: [
                    DropdownMenuItem(value: 'low', child: 'Низкий (сидячая работа)'),
                    DropdownMenuItem(value: 'medium', child: 'Средний (3-5 тренировок)'),
                    DropdownMenuItem(value: 'high', child: 'Высокий (спортсмен)'),
                  ],
                  onChanged: (v) => setState(() => _activity = v!),
                ),
                SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text('Начать!', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final user = Provider.of<UserProvider>(context, listen: false);
      user.setUser({
        'name': _nameController.text,
        'age': int.parse(_ageController.text),
        'gender': _gender,
        'height': int.parse(_heightController.text),
        'weight': double.parse(_weightController.text),
        'goal': _goal,
        'activity': _activity,
      });
    }
  }
}

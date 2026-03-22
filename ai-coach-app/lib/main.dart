import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'providers/user_provider.dart';
import 'providers/meal_provider.dart';
import 'providers/workout_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MealProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
      ],
      child: AICoachApp(),
    ),
  );
}

class AICoachApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Coach',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: Consumer<UserProvider>(
        builder: (context, user, _) {
          return user.isOnboarded ? HomeScreen() : OnboardingScreen();
        },
      ),
    );
  }
}

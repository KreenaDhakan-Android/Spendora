import 'package:flutter/material.dart';
import 'screens/splash_screen/splash_screen.dart';
import 'utils/app_colors.dart';

void main() {
  runApp(const SpendoraApp());
}

class SpendoraApp extends StatelessWidget {
  const SpendoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spendora',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryPurple,
          primary: AppColors.primaryPurple,
          secondary: AppColors.deepPurple,
          surface: AppColors.white,
        ),

        fontFamily: 'Roboto',
      ),

      home: const SplashScreen(),
    );
  }
}

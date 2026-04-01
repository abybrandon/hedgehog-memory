import 'package:flutter/material.dart';
import 'package:landaya/dashboard/home_screen.dart';
import 'package:landaya/onboarding/onboarding_screen.dart';
import 'package:landaya/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() async {
  // Wajib ditambahkan kalau kita pakai async/await sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Cek apakah user sudah pernah menyelesaikan onboarding
  final prefs = await SharedPreferences.getInstance();
  final bool isOnboardingComplete = prefs.getBool('onboarding_complete') ?? false;

  runApp(MyApp(showHome: isOnboardingComplete));
}

class MyApp extends StatelessWidget {
  final bool showHome;
  
  const MyApp({Key? key, required this.showHome}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Landaya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Kalau true -> langsung ke HomeScreen. Kalau false -> ke OnboardingScreen dulu
      home: showHome ? const HomeScreen() : const OnboardingScreen(),
    );
  }
}
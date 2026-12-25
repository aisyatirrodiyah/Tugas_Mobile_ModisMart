import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const ModisMartApp());
}

class ModisMartApp extends StatelessWidget {
  final bool skipSplash;
  const ModisMartApp({super.key, this.skipSplash = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ModisMart - Fashion & Accessories Marketplace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEE4D2D),
          primary: const Color(0xFFEE4D2D),
          secondary: const Color(0xFFFF7337),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F5F7),
        fontFamily: 'Roboto',
      ),
      home: skipSplash ? const AuthScreen() : const SplashScreen(),
    );
  }
}

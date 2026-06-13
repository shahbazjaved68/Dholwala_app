// lib/main.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';         
import 'screens/auth_screen.dart';

void main() async {
  // ────────────────────────────────────────────────────────────────
  // 1. Ensure Flutter bindings are initialized
  // 2. Initialize Firebase BEFORE running the app
  // ────────────────────────────────────────────────────────────────
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // =============================================
      // APP-WIDE SETTINGS & THEMING
      // =============================================
      title: 'Dholki App',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),

      // =============================================
      // STARTING SCREEN = Login / Signup screen
      // =============================================
home: const AuthScreen(initialTab: 0),

      // You can add named routes later
      // routes: {
      //   '/home': (context) => const HomeScreen(),
      //   '/profile': (context) => const ProfileScreen(),
      // },
    );
  }
}
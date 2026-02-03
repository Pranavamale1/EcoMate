import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

// Import your new separate screens
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Check if walkthrough is seen
  final prefs = await SharedPreferences.getInstance();
  final bool seenWalkthrough = prefs.getBool('seenWalkthrough') ?? false;

  runApp(EcoMateApp(seenWalkthrough: seenWalkthrough));
}

class EcoMateApp extends StatelessWidget {
  final bool seenWalkthrough;
  const EcoMateApp({super.key, required this.seenWalkthrough});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        textTheme: GoogleFonts.interTextTheme(),
        scaffoldBackgroundColor: const Color(0xFFF0FDF4),
      ),
      // Logic: Start with Splash, let Splash handle the decision
      home: const SplashScreen(),
    );
  }
}

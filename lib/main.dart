import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';

void main() async {    // INITIALIZING FIREBASE
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(   // connects app to firebase
    options: DefaultFirebaseOptions.currentPlatform,  // SELECTS PLATForm
  );

  runApp(const CampusProfileApp());
}

class CampusProfileApp extends StatelessWidget {
  const CampusProfileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Campus Profile",
      theme: ThemeData(   // look of your entire app
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
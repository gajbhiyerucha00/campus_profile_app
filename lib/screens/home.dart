// lib/screens/home_screen.dart
// Routes to StudentDashboard or TeacherDashboard based on Firestore role

// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'student_dashboard.dart';
// import 'teacher_dashboard.dart';
// import 'login_screen.dart';
// import '../services/auth_service.dart';

// class HomeScreen extends StatefulWidget {    
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final _authService = AuthService();

//   Future<String?> _getUserRole() async {   // checks if the user is a student or teacher 
//     final uid = FirebaseAuth.instance.currentUser?.uid;   // if user is not logged in then show null
//     if (uid == null) return null;

//     final studentDoc = await FirebaseFirestore.instance
//         .collection('students').doc(uid).get();
//     if (studentDoc.exists) return 'student';

//     final teacherDoc = await FirebaseFirestore.instance
//         .collection('teachers').doc(uid).get();
//     if (teacherDoc.exists) return 'teacher';

//     return null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<String?>(
//       future: _getUserRole(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {  // while fetching the details showing loading spinner and message loading your profile
//           return const Scaffold(
//             backgroundColor: Color(0xFFF8FAFC),
//             body: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: Color(0xFF2563EB)),  //showing loading spinner
//                   SizedBox(height: 16),
//                   Text('Loading your profile...',
//                       style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
//                 ],
//               ),
//             ),
//           );
//         }

//         final role = snapshot.data;
//         if (role == 'student') return const StudentDashboard();
//         if (role == 'teacher') return const TeacherDashboard();

//         _authService.signOut();  // if user not found in database force logout and send back to login
//         return const LoginScreen();
//       },
//     );
//   }
// }

// lib/screens/home.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_dashboard.dart';
import 'teacher_dashboard.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();

  Future<String?> _getUserRole() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    // First check 'students' collection
    final studentDoc = await FirebaseFirestore.instance
        .collection('students').doc(uid).get();
    if (studentDoc.exists) return 'student';

    // Then check 'teachers' collection
    final teacherDoc = await FirebaseFirestore.instance
        .collection('teachers').doc(uid).get();
    if (teacherDoc.exists) return 'teacher';

    // Finally check 'users' collection using role field
    final userDoc = await FirebaseFirestore.instance
        .collection('users').doc(uid).get();
    if (userDoc.exists) {
      final role = userDoc.data()?['role'];
      if (role == 'student') return 'student';
      if (role == 'teacher') return 'teacher';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getUserRole(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF2563EB)),
                  SizedBox(height: 16),
                  Text('Loading your profile...',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
                ],
              ),
            ),
          );
        }

        final role = snapshot.data;
        if (role == 'student') return const StudentDashboard();
        if (role == 'teacher') return const TeacherDashboard();

        // Safe signOut after build
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await _authService.signOut();
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          }
        });

        return const Scaffold(
          backgroundColor: Color(0xFFF8FAFC),
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFF2563EB)),
          ),
        );
      },
    );
  }
}
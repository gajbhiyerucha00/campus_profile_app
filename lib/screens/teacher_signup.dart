import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class TeacherSignup extends StatefulWidget {
  const TeacherSignup({super.key});

  @override
  State<TeacherSignup> createState() => _TeacherSignupState();
}

class _TeacherSignupState extends State<TeacherSignup> {

  final name = TextEditingController();
  final facultyId = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  final AuthService auth = AuthService();

  void signup() {

    auth.signUpTeacher(
        name.text,
        facultyId.text,
        email.text,
        password.text);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Teacher Signup")),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [

            TextField(
              controller: name,
              decoration:
                  const InputDecoration(labelText: "Faculty Name"),
            ),

            TextField(
              controller: facultyId,
              decoration:
                  const InputDecoration(labelText: "Faculty ID"),
            ),

            TextField(
              controller: email,
              decoration:
                  const InputDecoration(labelText: "Email"),
            ),

            TextField(
              controller: password,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: "Password"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
                onPressed: signup,
                child: const Text("Sign Up"))
          ],
        ),
      ),
    );
  }
}
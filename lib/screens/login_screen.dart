import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import 'student_signup.dart';
import 'teacher_signup.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final input = TextEditingController();
  final password = TextEditingController();

  final AuthService auth = AuthService();

  void loginUser() async {

    String email = input.text;

    if (Validators.validPRN(input.text)) {

      var result = await FirebaseFirestore.instance
          .collection("users")
          .where("prn", isEqualTo: input.text)
          .get();

      if (result.docs.isEmpty) {
        showError("PRN not found");
        return;
      }

      email = result.docs.first["email"];
    }

    await auth.login(email, password.text);
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(
                Icons.school,
                size: 70,
                color: Colors.indigo,
              ),

              const SizedBox(height: 10),

              const Text(
                "Campus Profile",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 40),

              TextField(
                controller: input,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person),
                  labelText: "Email or PRN",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock),
                  labelText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loginUser,
                  child: const Text("Login"),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  TextButton(
                    child: const Text("Student Signup"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentSignup(),
                        ),
                      );
                    },
                  ),

                  TextButton(
                    child: const Text("Teacher Signup"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TeacherSignup(),
                        ),
                      );
                    },
                  ),

                ],
              )

            ],
          ),
        ),
      ),
    );
  }
}
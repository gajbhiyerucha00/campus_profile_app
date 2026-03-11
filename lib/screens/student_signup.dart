import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';

class StudentSignup extends StatefulWidget {
  const StudentSignup({super.key});

  @override
  State<StudentSignup> createState() => _StudentSignupState();
}

class _StudentSignupState extends State<StudentSignup> {

  final name = TextEditingController();
  final prn = TextEditingController();
  final mobile = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  final AuthService auth = AuthService();

  @override
  void dispose() {
    name.dispose();
    prn.dispose();
    mobile.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void signup() {

    if (!Validators.validName(name.text)) {
      showError("Name must contain only alphabets");
      return;
    }

    if (!Validators.validPRN(prn.text)) {
      showError("PRN must be exactly 8 digits");
      return;
    }

    if (!Validators.validMobile(mobile.text)) {
      showError("Mobile number must be 10 digits");
      return;
    }

    if (!Validators.validEmail(email.text)) {
      showError("Invalid email format");
      return;
    }

    auth.signUpStudent(
      name.text,
      prn.text,
      mobile.text,
      email.text,
      password.text,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Signup"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Center(
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            child: Padding(
              padding: const EdgeInsets.all(20),

              child: ListView(
                shrinkWrap: true,
                children: [

                  const Text(
                    "Create Student Account",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: name,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person),
                      labelText: "Student Name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: prn,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.badge),
                      labelText: "PRN (8 digits)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: mobile,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.phone),
                      labelText: "Mobile Number",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: email,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.email),
                      labelText: "College Email",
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

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: signup,
                      child: const Text("Create Account"),
                    ),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
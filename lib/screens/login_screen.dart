// lib/screens/login_screen.dart
//login using email or prn redirecting to their profile after login and navigating signup or forgot password

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../services/auth_service.dart';
// import '../utils/validators.dart';
// import 'student_signup.dart';
// import 'teacher_signup.dart';
// import 'forgot_password.dart';
// import 'home.dart';
// import 'teacher_dashboard.dart';
// import 'student_dashboard.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _inputController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _authService = AuthService();  // connects login to backend logic

//   bool _isLoading = false; //loading spinner
//   bool _obscurePassword = true; // show/hide password

//   @override
//   void dispose() { // prevents memory leaks 
//     _inputController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   Future<void> _login() async {   // brain of login system
//     if (!_formKey.currentState!.validate()) return;  //validating form stops login if inputs are invalid
//     setState(() => _isLoading = true);

//     String email = _inputController.text.trim().toLowerCase(); // user can enter their details like email or prn to enter

//     // If PRN entered, looks up email
//     if (Validators.validatePRN(email) == null) {
//       final result = await FirebaseFirestore.instance
//           .collection('users')  // fetching email from firestore
//           .where('prn', isEqualTo: _inputController.text.trim())
//           .limit(1)
//           .get();

//       if (result.docs.isEmpty) {
//         setState(() => _isLoading = false);
//         _showSnackBar('PRN not found', isError: true); //error if prn in not found
//         return;
//       }
//       email = result.docs.first['email'];  //if found
//     }

//     final result = await _authService.login(
//       email: email,
//       password: _passwordController.text,
//     );

//     if (!mounted) return;
//     setState(() => _isLoading = false);

//     if (result['success']) {
//       Navigator.pushReplacement(context,  //moves to role based routing screen
//           MaterialPageRoute(builder: (_) => const HomeScreen()));
//     } else {
//       _showSnackBar(result['message'], isError: true); //error message if not found
//     }
//   }

//   void _showSnackBar(String message, {bool isError = false}) {   
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//       content: Text(message),
//       backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF2563EB),
//       behavior: SnackBarBehavior.floating,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//     ));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                       child: const Icon(Icons.school_rounded, color: Colors.white, size: 32),
//                     ),
//                     const SizedBox(height: 12),
//                     const Text('CampusProfile',
//                         style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 4),
//                     Text('VIT Campus Portal',
//                         style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
//                     const SizedBox(height: 20),
//                     const Text('Welcome Back!',
//                         style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
//                     const SizedBox(height: 4),
//                     Text('Sign in with your @vit.edu email or PRN',
//                         style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
//                   ],
//                 ),
//               ),

//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           const Text('Sign In',
//                               textAlign: TextAlign.center,
//                               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
//                           const SizedBox(height: 4),
//                           const Text('Use your @vit.edu email or PRN number',
//                               textAlign: TextAlign.center,
//                               style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
//                           const SizedBox(height: 20),

//                           _buildLabel('Email or PRN'),
//                           const SizedBox(height: 6),
//                           TextFormField(
//                             controller: _inputController,
//                             keyboardType: TextInputType.emailAddress,
//                             style: const TextStyle(fontSize: 14),
//                             decoration: _inputDeco(hint: 'yourname@vit.edu or 10-digit PRN', icon: Icons.person_outline_rounded),
//                             validator: (v) {
//                               if (v == null || v.trim().isEmpty) return 'Email or PRN is required';
//                               final isPRN = Validators.validatePRN(v) == null;
//                               final isEmail = Validators.validateCollegeEmail(v) == null;
//                               if (!isPRN && !isEmail) return 'Enter a valid @vit.edu email or 10-digit PRN';
//                               return null;
//                             },
//                           ),
//                           const SizedBox(height: 14),

//                           _buildLabel('Password'),
//                           const SizedBox(height: 6),
//                           TextFormField(
//                             controller: _passwordController,
//                             obscureText: _obscurePassword,
//                             style: const TextStyle(fontSize: 14),
//                             validator: (v) => v == null || v.isEmpty ? 'Password is required' : null,
//                             decoration: _inputDeco(hint: '••••••••', icon: Icons.lock_outline_rounded).copyWith(
//                               suffixIcon: IconButton(
//                                 icon: Icon(
//                                   _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
//                                   color: const Color(0xFF94A3B8), size: 18,
//                                 ),
//                                 onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
//                               ),
//                             ),
//                           ),

//                           Align(
//                             alignment: Alignment.centerRight,
//                             child: TextButton(
//                               onPressed: () => Navigator.push(context,
//                                   MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
//                               style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
//                               child: const Text('Forgot Password?',
//                                   style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600, fontSize: 12)),
//                             ),
//                           ),
//                           const SizedBox(height: 4),

//                           SizedBox(
//                             height: 44,
//                             child: ElevatedButton(
//                               onPressed: _isLoading ? null : _login,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF2563EB),
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                                 elevation: 0,
//                               ),
//                               child: _isLoading
//                                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
//                                   : const Text('Sign In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
//                             ),
//                           ),
//                           const SizedBox(height: 16),

//                           Row(children: [
//                             Expanded(child: Divider(color: Colors.grey.shade200)),
//                             Padding(
//                               padding: const EdgeInsets.symmetric(horizontal: 10),
//                               child: Text("New here?", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
//                             ),
//                             Expanded(child: Divider(color: Colors.grey.shade200)),
//                           ]),
//                           const SizedBox(height: 12),

//                           SizedBox(
//                             height: 42,
//                             child: OutlinedButton.icon(
//                               onPressed: () => Navigator.push(context,
//                                   MaterialPageRoute(builder: (_) => const StudentSignupScreen())),
//                               icon: const Icon(Icons.school_rounded, size: 16),
//                               label: const Text('Sign up as Student', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//                               style: OutlinedButton.styleFrom(
//                                 foregroundColor: const Color(0xFF2563EB),
//                                 side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
//                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 8),

//                           SizedBox(
//                             height: 42,
//                             child: OutlinedButton.icon(
//                               onPressed: () => Navigator.push(context,
//                                   MaterialPageRoute(builder: (_) => const TeacherSignupScreen())),
//                               icon: const Icon(Icons.person_pin_rounded, size: 16),
//                               label: const Text('Sign up as Faculty', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
//                               style: OutlinedButton.styleFrom(
//                                 foregroundColor: const Color(0xFF059669),
//                                 side: const BorderSide(color: Color(0xFF059669), width: 1.5),
//                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),

//               Padding(
//                 padding: const EdgeInsets.only(bottom: 16),
//                 child: Text('VIT Campus Portal © 2025',
//                     style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLabel(String label) => Text(label,
//       style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)));

//   InputDecoration _inputDeco({required String hint, required IconData icon}) {
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
//       prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 18),
//       filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
//       enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
//       focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
//       errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E))),
//       focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 1.5)),
//       errorStyle: const TextStyle(fontSize: 11),
//     );
//   }
// }




// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import 'student_signup.dart';
import 'teacher_signup.dart';
import 'forgot_password.dart';
import 'home.dart';
// import 'teacher_dashboard.dart';
// import 'student_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inputController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _inputController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    String email = _inputController.text.trim().toLowerCase();

    // If PRN entered, look up email from both 'users' and 'students' collections
    if (Validators.validatePRN(email) == null) {
      String? foundEmail;

      // Check 'users' collection first (covers teachers with facultyId / students with prn)
      final usersResult = await FirebaseFirestore.instance
          .collection('users')
          .where('prn', isEqualTo: _inputController.text.trim())
          .limit(1)
          .get();

      if (usersResult.docs.isNotEmpty) {
        foundEmail = usersResult.docs.first['email'];
      }

      // If not found in 'users', check 'students' collection
      if (foundEmail == null) {
        final studentsResult = await FirebaseFirestore.instance
            .collection('students')
            .where('prn', isEqualTo: _inputController.text.trim())
            .limit(1)
            .get();

        if (studentsResult.docs.isNotEmpty) {
          foundEmail = studentsResult.docs.first['email'];
        }
      }

      if (foundEmail == null) {
        setState(() => _isLoading = false);
        _showSnackBar('PRN not found', isError: true);
        return;
      }

      email = foundEmail;
    }

    final result = await _authService.login(
      email: email,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      _showSnackBar(result['message'], isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF2563EB),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 12),
                    const Text('CampusProfile',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('VIT Campus Portal',
                        style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                    const SizedBox(height: 20),
                    const Text('Welcome Back!',
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Sign in with your @vit.edu email or PRN',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Sign In',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          const SizedBox(height: 4),
                          const Text('Use your @vit.edu email or PRN number',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                          const SizedBox(height: 20),

                          _buildLabel('Email or PRN'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _inputController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(fontSize: 14),
                            decoration: _inputDeco(hint: 'yourname@vit.edu or 10-digit PRN', icon: Icons.person_outline_rounded),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Email or PRN is required';
                              final isPRN = Validators.validatePRN(v) == null;
                              final isEmail = Validators.validateCollegeEmail(v) == null;
                              if (!isPRN && !isEmail) return 'Enter a valid @vit.edu email or 10-digit PRN';
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          _buildLabel('Password'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(fontSize: 14),
                            validator: (v) => v == null || v.isEmpty ? 'Password is required' : null,
                            decoration: _inputDeco(hint: '••••••••', icon: Icons.lock_outline_rounded).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: const Color(0xFF94A3B8), size: 18,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                          ),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32)),
                              child: const Text('Forgot Password?',
                                  style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600, fontSize: 12)),
                            ),
                          ),
                          const SizedBox(height: 4),

                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Text('Sign In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(height: 16),

                          Row(children: [
                            Expanded(child: Divider(color: Colors.grey.shade200)),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Text("New here?", style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                            ),
                            Expanded(child: Divider(color: Colors.grey.shade200)),
                          ]),
                          const SizedBox(height: 12),

                          SizedBox(
                            height: 42,
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const StudentSignupScreen())),
                              icon: const Icon(Icons.school_rounded, size: 16),
                              label: const Text('Sign up as Student', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF2563EB),
                                side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          SizedBox(
                            height: 42,
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const TeacherSignupScreen())),
                              icon: const Icon(Icons.person_pin_rounded, size: 16),
                              label: const Text('Sign up as Faculty', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF059669),
                                side: const BorderSide(color: Color(0xFF059669), width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text('VIT Campus Portal © 2025',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) => Text(label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)));

  InputDecoration _inputDeco({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 18),
      filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E))),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 1.5)),
      errorStyle: const TextStyle(fontSize: 11),
    );
  }
}


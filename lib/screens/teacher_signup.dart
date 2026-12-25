// lib/screens/teacher_signup.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import 'otp_verification.dart';

class TeacherSignupScreen extends StatefulWidget {
  const TeacherSignupScreen({super.key});

  @override
  State<TeacherSignupScreen> createState() => _TeacherSignupScreenState();
}

class _TeacherSignupScreenState extends State<TeacherSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _nameController = TextEditingController();
  final _facultyIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final Map<String, bool> _touched = {
    'name': false, 'facultyId': false, 'mobile': false,
    'email': false, 'password': false, 'confirm': false,
  };

  String? _selectedDepartment;
  String? _selectedDesignation;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  final List<String> _departments = [
    'Computer Science', 'Electronics', 'Mechanical', 'Civil',
    'Chemical', 'Electrical', 'Information Technology',
    'Mathematics', 'Physics', 'Management Studies',
  ];
  final List<String> _designations = [
    'Assistant Professor', 'Associate Professor', 'Professor',
    'Head of Department', 'Dean', 'Lecturer', 'Lab Instructor',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _facultyIdController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateFacultyId(String? value) {
    if (value == null || value.trim().isEmpty) return 'Faculty ID is required';
    if (!RegExp(r'^[a-zA-Z0-9]{4,12}$').hasMatch(value.trim())) {
      return 'Faculty ID: 4–12 alphanumeric characters';
    }
    return null;
  }

  Future<void> _sendOTP() async {
    setState(() => _touched.updateAll((k, v) => true));
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final mobileUnique = await _authService.isMobileUnique(_mobileController.text.trim());
    if (!mobileUnique) {
      setState(() => _isLoading = false);
      _showSnackBar('This mobile number is already registered', isError: true);
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final otp = _authService.generateOTP();

    final result = await _authService.sendOTP(
      email: email,
      name: _nameController.text.trim(),
      otp: otp,
    );

    setState(() => _isLoading = false);
    if (!mounted) return;

    if (result['success']) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OTPVerificationScreen(
            email: email,
            name: _nameController.text.trim(),
            mode: OTPMode.signup,
            role: 'teacher',
            prn: _facultyIdController.text.trim(),
            mobile: _mobileController.text.trim(),
            password: _passwordController.text,
            branch: _selectedDepartment!,
            year: _selectedDesignation!,
          ),
        ),
      );
    } else {
      _showSnackBar(result['message'], isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? const Color(0xFFE53E3E) : const Color(0xFF059669),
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
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF065F46), Color(0xFF059669)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 6),
                        const Text('CampusProfile',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        const Spacer(),
                        const SizedBox(width: 32),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Faculty Registration',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('An OTP will be sent to your email',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 12)),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4))],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _sectionTitle('Personal Information', Icons.person_outline_rounded),
                          const SizedBox(height: 12),

                          _buildLabel('Full Name'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _nameController,
                            style: const TextStyle(fontSize: 14),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]'))],
                            decoration: _inputDeco(hint: 'Dr. / Prof. Full Name', icon: Icons.badge_outlined),
                            onChanged: (_) => setState(() => _touched['name'] = true),
                            validator: Validators.validateName,
                            autovalidateMode: _touched['name']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 12),

                          _buildLabel('Faculty ID'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _facultyIdController,
                            style: const TextStyle(fontSize: 14),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')), LengthLimitingTextInputFormatter(12)],
                            decoration: _inputDeco(hint: 'e.g. FAC2021 (4–12 chars)', icon: Icons.numbers_rounded),
                            onChanged: (_) => setState(() => _touched['facultyId'] = true),
                            validator: _validateFacultyId,
                            autovalidateMode: _touched['facultyId']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 12),

                          _buildLabel('Mobile Number'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _mobileController,
                            style: const TextStyle(fontSize: 14),
                            keyboardType: TextInputType.phone,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                            decoration: _inputDeco(hint: '10-digit mobile number', icon: Icons.phone_outlined),
                            onChanged: (_) => setState(() => _touched['mobile'] = true),
                            validator: Validators.validateMobile,
                            autovalidateMode: _touched['mobile']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 16),

                          _sectionTitle('Academic Details', Icons.school_outlined),
                          const SizedBox(height: 12),

                          _buildLabel('Department'),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<String>(
                            value: _selectedDepartment,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                            decoration: _inputDeco(hint: 'Select department', icon: Icons.account_tree_outlined),
                            items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                            onChanged: (v) => setState(() => _selectedDepartment = v),
                            validator: (v) => v == null || v.isEmpty ? 'Please select your department' : null,
                          ),
                          const SizedBox(height: 12),

                          _buildLabel('Designation'),
                          const SizedBox(height: 5),
                          DropdownButtonFormField<String>(
                            value: _selectedDesignation,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                            decoration: _inputDeco(hint: 'Select designation', icon: Icons.work_outline_rounded),
                            items: _designations.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                            onChanged: (v) => setState(() => _selectedDesignation = v),
                            validator: (v) => v == null || v.isEmpty ? 'Please select your designation' : null,
                          ),
                          const SizedBox(height: 16),

                          _sectionTitle('Account Setup', Icons.lock_outline_rounded),
                          const SizedBox(height: 12),

                          _buildLabel('College Email'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(fontSize: 14),
                            keyboardType: TextInputType.emailAddress,
                            decoration: _inputDeco(hint: 'yourname@vit.edu', icon: Icons.email_outlined),
                            onChanged: (_) => setState(() => _touched['email'] = true),
                            validator: Validators.validateCollegeEmail,
                            autovalidateMode: _touched['email']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 12),

                          _buildLabel('Password'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(fontSize: 14),
                            decoration: _inputDeco(hint: 'Min 8 chars, uppercase, number, symbol', icon: Icons.lock_outline_rounded).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: const Color(0xFF94A3B8), size: 18),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            onChanged: (_) => setState(() => _touched['password'] = true),
                            validator: Validators.validatePassword,
                            autovalidateMode: _touched['password']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 6),
                          Row(children: [_pwdHint('8+ chars'), _pwdHint('Uppercase'), _pwdHint('Number'), _pwdHint('Symbol')]),
                          const SizedBox(height: 12),

                          _buildLabel('Confirm Password'),
                          const SizedBox(height: 5),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirm,
                            style: const TextStyle(fontSize: 14),
                            decoration: _inputDeco(hint: 'Re-enter your password', icon: Icons.lock_outline_rounded).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: const Color(0xFF94A3B8), size: 18),
                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                            onChanged: (_) => setState(() => _touched['confirm'] = true),
                            validator: (v) => Validators.validateConfirmPassword(v, _passwordController.text),
                            autovalidateMode: _touched['confirm']! ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled,
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _sendOTP,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Send OTP', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                        SizedBox(width: 6),
                                        Icon(Icons.arrow_forward_rounded, size: 16),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: RichText(
                                text: const TextSpan(
                                  text: 'Already have an account? ',
                                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                                  children: [
                                    TextSpan(text: 'Sign In', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, color: const Color(0xFF059669), size: 16),
      const SizedBox(width: 6),
      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
    ],
  );

  Widget _buildLabel(String label) => Text(label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)));

  Widget _pwdHint(String label) => Expanded(
    child: Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(4)),
      child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
    ),
  );

  InputDecoration _inputDeco({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 17),
      filled: true, fillColor: const Color(0xFFF8FAFC), isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E))),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE53E3E), width: 1.5)),
      errorStyle: const TextStyle(fontSize: 11),
    );
  }
}

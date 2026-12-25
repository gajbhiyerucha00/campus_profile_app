// lib/services/auth_service.dart
//core backend logic (authentication + OTP + Database operations)

import 'dart:math';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;     //for login/signup
  final FirebaseFirestore _db = FirebaseFirestore.instance;     // to store user + otp data

  static const String _serviceId = 'service_chu8f3s';     // for sending mails through emailjs
  static const String _templateId = 'template_p8en14k';
  static const String _publicKey = 'QWk5epMuF7OIgL_e4';

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  String generateOTP() {                              // generating otp 
    final random = Random.secure();
    return (100000 + random.nextInt(900000)).toString();
  }

  // ─── Send OTP via EmailJS REST API directly ───────────────────────────────
  Future<Map<String, dynamic>> sendOTP({
    required String email,
    required String name,
    required String otp,
  }) async {
    try {
      final expiry = DateTime.now().add(const Duration(minutes: 5));
      final expiryTime =
          '${expiry.hour.toString().padLeft(2, '0')}:${expiry.minute.toString().padLeft(2, '0')}';

      // Store OTP in Firestore
      await _db.collection('otps').doc(email).set({     // storing otp in firestore 
        'otp': otp,
        'createdAt': FieldValue.serverTimestamp(),
        'expiryMinutes': 5,
      });

      // Call EmailJS REST API
      final response = await http.post(                     // sending email using emailjs api
        Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
        headers: {
          'Content-Type': 'application/json',
          'origin': 'http://localhost',
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': _templateId,
          'user_id': _publicKey,
          'template_params': {
            'to_email': email,
            'passcode': otp,
            'time': expiryTime,
          },
        }),
      );

      debugPrint('EmailJS: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {    // response handling
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Email failed: ${response.body}'};
      }
    } catch (e) {
      debugPrint('sendOTP error: $e');
      return {'success': false, 'message': 'Failed to send OTP: $e'};
    }
  }

  // ─── Verify OTP ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> verifyOTP({    // fetch otp from firestore --> checks if exists --> check expiry -->  compare otp
    required String email,
    required String enteredOTP,
  }) async {
    try {
      final doc = await _db.collection('otps').doc(email).get();

      if (!doc.exists) {
        return {'success': false, 'message': 'OTP expired or not found. Please resend.'};
      }

      final data = doc.data()!;
      final storedOTP = data['otp'] as String;
      final createdAt = (data['createdAt'] as Timestamp).toDate();
      final expiryMinutes = data['expiryMinutes'] as int? ?? 5;

      if (DateTime.now().difference(createdAt).inMinutes >= expiryMinutes) {    // if expired delete otp 
        await _db.collection('otps').doc(email).delete();
        return {'success': false, 'message': 'OTP expired. Please request a new one.'};
      }
    
      if (storedOTP != enteredOTP) {      // if wrong --> error  if correct --> delete otp + success
        return {'success': false, 'message': 'Incorrect OTP. Please try again.'};
      }

      await _db.collection('otps').doc(email).delete();
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': 'Verification failed: $e'};
    }
  }

  // ─── Sign Up ──────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String password,
    required String prn,
    required String mobile,
    required String branch,
    required String year,
    String role = 'student',
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(   //creating ACCOUNT
        email: email,
        password: password,
      );

      await credential.user?.updateDisplayName(name);

      final Map<String, dynamic> data = {
        'name': name,
        'email': email,
        'mobile': mobile,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      };

      if (role == 'teacher') {    // wheather the person is a student or teacher
        data['facultyId'] = prn;
        data['department'] = branch;
        data['designation'] = year;
        await _db.collection('teachers').doc(credential.user!.uid).set(data);
      } else {
        data['prn'] = prn;
        data['branch'] = branch;
        data['year'] = year;
        data['profileComplete'] = 0;
        data['certifications'] = [];
        data['hackathons'] = [];
        data['sports'] = [];
        data['skills'] = [];
        data['interests'] = [];
        data['careerInterests'] = {};
        await _db.collection('students').doc(credential.user!.uid).set(data);
      }

      await _db.collection('users').doc(credential.user!.uid).set(data);   //this stores all users bothh students and teachers in users
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      String message = 'Sign up failed';
      if (e.code == 'email-already-in-use') message = 'This email is already registered';
      if (e.code == 'weak-password') message = 'Password is too weak';
      return {'success': false, 'message': message};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ─── Login ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login({   
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return {'success': true};
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed';  // HANDLING errors like :
      if (e.code == 'user-not-found') message = 'No account found with this email';
      if (e.code == 'wrong-password') message = 'Incorrect password';
      if (e.code == 'invalid-credential') message = 'Invalid email or password';
      if (e.code == 'too-many-requests') message = 'Too many attempts. Try again later';
      return {'success': false, 'message': message};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ─── Password Reset ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> sendPasswordResetOTP({
    required String email,
    required String name,
  }) async {
    try {
      final userDoc = await _db  // checks if the user exists
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (userDoc.docs.isEmpty) {
        return {'success': false, 'message': 'No account found with this email'};
      }

      final otp = generateOTP();   // then sends passwords
      return await sendOTP(email: email, name: name, otp: otp);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> updatePassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return {'success': true};
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  // ─── Sign Out ─────────────────────────────────────────────────────────────
  Future<void> signOut() async => _auth.signOut();

  // ─── Uniqueness Checks ────────────────────────────────────────────────────
  Future<bool> isPRNUnique(String prn) async {
    final q = await _db.collection('students').where('prn', isEqualTo: prn).limit(1).get();
    return q.docs.isEmpty;
  }

  Future<bool> isFacultyIdUnique(String facultyId) async {
    final q = await _db.collection('teachers').where('facultyId', isEqualTo: facultyId).limit(1).get();
    return q.docs.isEmpty;
  }

  Future<bool> isMobileUnique(String mobile) async {
    final sq = await _db.collection('students').where('mobile', isEqualTo: mobile).limit(1).get();
    if (sq.docs.isNotEmpty) return false;
    final tq = await _db.collection('teachers').where('mobile', isEqualTo: mobile).limit(1).get();
    return tq.docs.isEmpty;
  }
}

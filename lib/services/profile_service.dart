// lib/services/profile_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUid => _auth.currentUser?.uid;

  // ── Calculate profile completion % ──────────────────────────────────────
  int calcCompletion(Map<String, dynamic> data) {
    final checks = [
      (data['name'] ?? '').isNotEmpty,
      (data['mobile'] ?? '').isNotEmpty,
      (data['branch'] ?? '').isNotEmpty,
      (data['year'] ?? '').isNotEmpty,
      (data['email'] ?? '').isNotEmpty,
      ((data['skills'] as List?)?.length ?? 0) >= 3,
      ((data['certifications'] as List?)?.length ?? 0) >= 1,
      ((data['hackathons'] as List?)?.length ?? 0) >= 1,
      ((data['sports'] as List?)?.length ?? 0) >= 1,
      (data['careerInterests'] as Map?)?.isNotEmpty == true,
    ];
    final done = checks.where((c) => c).length;
    return ((done / checks.length) * 100).round();
  }

  // ── Get student profile ──────────────────────────────────────────────────
  Future<Map<String, dynamic>?> getStudentProfile(String uid) async {
    final doc = await _db.collection('students').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    data['uid'] = uid;
    data['profileComplete'] = calcCompletion(data);
    return data;
  }

  // ── Update student profile ───────────────────────────────────────────────
  Future<void> updateStudentProfile(String uid, Map<String, dynamic> updates) async {
    // Get current data to recalculate completion
    final doc = await _db.collection('students').doc(uid).get();
    final current = doc.data() ?? {};
    final merged = {...current, ...updates};
    final completion = calcCompletion(merged);
    updates['profileComplete'] = completion;

    await _db.collection('students').doc(uid).update(updates);
    await _db.collection('users').doc(uid).update(updates);
  }

  // ── Get all students (for teacher) ──────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllStudents() async {
    final snap = await _db.collection('students').get();
    return snap.docs.map((d) {
      final data = d.data();
      data['uid'] = d.id;
      data['profileComplete'] = calcCompletion(data);
      return data;
    }).toList();
  }

  // ── Stream student profile (real-time) ──────────────────────────────────
  Stream<Map<String, dynamic>?> streamStudentProfile(String uid) {
    return _db.collection('students').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data()!;
      data['uid'] = uid;
      data['profileComplete'] = calcCompletion(data);
      return data;
    });
  }
}

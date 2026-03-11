import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future signUpStudent(
      String name,
      String prn,
      String mobile,
      String email,
      String password) async {

    UserCredential user =
        await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password);

    await user.user!.sendEmailVerification();

    await _db.collection("users").doc(user.user!.uid).set({
      "name": name,
      "prn": prn,
      "mobile": mobile,
      "email": email,
      "role": "student"
    });
  }

  Future signUpTeacher(
      String name,
      String facultyId,
      String email,
      String password) async {

    UserCredential user =
        await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password);

    await user.user!.sendEmailVerification();

    await _db.collection("users").doc(user.user!.uid).set({
      "name": name,
      "facultyId": facultyId,
      "email": email,
      "role": "teacher"
    });
  }

  Future login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
        email: email,
        password: password);
  }
}